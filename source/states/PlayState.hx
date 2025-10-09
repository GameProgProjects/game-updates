package states;

import Assets;
import core.GameConfig;
import core.LevelData;
import core.MouseLock;
import core.Raycaster;
import entities.BulletLightBlaster;
import entities.Player;
import entities.WeaponLightBlaster;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.text.FlxText;
import managers.EnemyManager;
import openfl.Lib;
import openfl.events.KeyboardEvent;
import openfl.events.MouseEvent;
import ui.GunOverlay;
import ui.HUD;
import ui.MiniMap;

class PlayState extends FlxState {
    var rc:Raycaster;
    var pl:Player;
    var em:EnemyManager;
    var hud:HUD;
    var crosshair:FlxSprite;
    var mini:MiniMap;
    var gun:GunOverlay; // 🔫 old gun overlay (keeping for reference)
    
    // 🎯 Light Blaster weapon system
    var weapon:WeaponLightBlaster;
    var bullets:Array<BulletLightBlaster> = [];

    var health:Int = 100;
    var shootCooldown:Float = 0;
    var timeLeft:Float = GameConfig.TIMER_START;
    var gameOver:Bool = false;
    var win:Bool = false;
    var overlay:FlxText;

    var camBobTimer:Float = 0;

    override public function create():Void {
        super.create();

        // 🎯 Load assets FIRST before creating any sprites
        Assets.loadLightBlasterAssets();

        FlxG.mouse.visible = false;
        FlxG.mouse.useSystemCursor = false;
        FlxG.signals.postStateSwitch.add(() -> FlxG.mouse.visible = false);

        MouseLock.enable();
        MouseLock.installMouseMove();

        var map = LevelData.pickRandom();
        var px = 1.5;
        var py = 1.5;
        var pa = 0.0;

        for (j in 0...map.length)
            for (i in 0...map[0].length)
                if (map[j].charAt(i) == 'P') {
                    px = i + 0.5;
                    py = j + 0.5;
                }

        pl = new Player(px, py, pa);
        rc = new Raycaster(map);
        add(rc);

        em = new EnemyManager();
        em.loadFromMap(map, GameConfig.MIN_ENEMIES);

		// Add all enemies to the state so they render as sprites
		for (enemy in em.list)
		{
			add(enemy);
		}

        hud = new HUD();
        add(hud);

        // 🎯 Image-based crosshair
        crosshair = new FlxSprite();
        
        if (Assets.crosshairGraphic != null) {
            // Load the crosshair image
            crosshair.loadGraphic(Assets.crosshairGraphic);
            crosshair.scale.set(2.0, 2.0); // Smaller, more reasonable scale
            crosshair.x = (GameConfig.SCREEN_W - crosshair.width) / 2;
            crosshair.y = (GameConfig.SCREEN_H - crosshair.height) / 2;
            trace("✅ Crosshair image loaded! Size: " + crosshair.width + "x" + crosshair.height + " (scaled to " + (crosshair.width * 2) + "x" + (crosshair.height * 2) + ")");
        } else {
            // Fallback if image not found
            crosshair.makeGraphic(4, 4, 0xffffffff);
            crosshair.x = (GameConfig.SCREEN_W - crosshair.width) / 2;
            crosshair.y = (GameConfig.SCREEN_H - crosshair.height) / 2;
            trace("❌ Crosshair image NOT loaded! Using fallback white square");
        }
        
        crosshair.scrollFactor.set(0, 0); // Don't scroll with camera
        crosshair.cameras = [FlxG.camera]; // Always visible on top
        add(crosshair);

        overlay = new FlxText(0, GameConfig.SCREEN_H / 2 - 40, GameConfig.SCREEN_W, "");
        overlay.setFormat(null, 28, 0xffffffff, "center");
        overlay.scrollFactor.set(0, 0);
        overlay.alpha = 0;
        add(overlay);

        // 🗺️ minimap
        mini = new MiniMap(map, 140, 4);
        add(mini);

        // 🔫 gun overlay (old system - commented out)
        // gun = new GunOverlay();
        // add(gun);
        
        // 🎯 Light Blaster weapon system
        weapon = new WeaponLightBlaster(
            GameConfig.SCREEN_W / 2 - 50,
            GameConfig.SCREEN_H - 280  // Moved up for better visibility
        );
        add(weapon);

        Lib.current.stage.addEventListener(MouseEvent.MOUSE_DOWN, onMouseDown);
        Lib.current.stage.addEventListener(KeyboardEvent.KEY_DOWN, onKeyDown);
    }

    override public function destroy():Void {
        super.destroy();
        Lib.current.stage.removeEventListener(MouseEvent.MOUSE_DOWN, onMouseDown);
        Lib.current.stage.removeEventListener(KeyboardEvent.KEY_DOWN, onKeyDown);
    }

    function onKeyDown(e:KeyboardEvent):Void {
        if (e.keyCode == 82) {
            // R key - reload weapon or reset game
            if (!gameOver && weapon != null) {
                weapon.reload();
            } else {
                FlxG.resetState();
            }
        }
    }

    function onMouseDown(_):Void shoot();

    override public function update(elapsed:Float):Void {
        super.update(elapsed);

        if (overlay.alpha < 1 && gameOver) overlay.alpha += elapsed * 1.5;
        if (gameOver) return;

        timeLeft -= elapsed;
        if (timeLeft <= 0) {
            timeLeft = 0;
            gameOver = true;
            overlay.text = "YOU DIED\nPress R to restart";
        }

        var mdx = MouseLock.getDX();
        pl.a += mdx * 0.0025;

        var spd = GameConfig.MOVE_SPEED * elapsed;
        var mx = 0.0;
        var my = 0.0;
        if (FlxG.keys.pressed.W) { mx += Math.cos(pl.a) * spd; my += Math.sin(pl.a) * spd; }
        if (FlxG.keys.pressed.S) { mx -= Math.cos(pl.a) * spd; my -= Math.sin(pl.a) * spd; }
        if (FlxG.keys.pressed.A) { mx += Math.cos(pl.a - Math.PI / 2) * spd; my += Math.sin(pl.a - Math.PI / 2) * spd; }
        if (FlxG.keys.pressed.D) { mx += Math.cos(pl.a + Math.PI / 2) * spd; my += Math.sin(pl.a + Math.PI / 2) * spd; }

        tryMove(mx, my);

        // camera bob
        var moving = (FlxG.keys.pressed.W || FlxG.keys.pressed.A || FlxG.keys.pressed.S || FlxG.keys.pressed.D);
        if (moving) camBobTimer += elapsed * 6; else camBobTimer *= 0.9;
        FlxG.camera.y = Math.sin(camBobTimer) * 3;
        FlxG.camera.x = Math.cos(camBobTimer * 0.5) * 2;

        em.update(elapsed, pl.x, pl.y);
        if (shootCooldown > 0) shootCooldown -= elapsed;

        if (!gameOver && em.living() == 0) {
            gameOver = true;
            overlay.text = "YOU WIN\nPress R to restart";
        }

        rc.renderScene(pl.x, pl.y, pl.a, em.list);
		// Position enemies as billboards on screen
		updateEnemyBillboards(pl.x, pl.y, pl.a);
        
        hud.updateHUD(health, em.living(), timeLeft, weapon.getAmmoString());
        mini.render(pl.x, pl.y, pl.a, em.list);
        // gun.updateGun(elapsed); // Old gun system - commented out
        
        // Clean up dead bullets
        var i = bullets.length;
        while (i-- > 0) {
            if (!bullets[i].alive) {
                bullets.splice(i, 1);
            }
        }
    }

    function tryMove(dx:Float, dy:Float):Void {
        var nx = pl.x + dx;
        var ny = pl.y + dy;
        if (!LevelData.isWall(Std.int(nx), Std.int(pl.y))) pl.x = nx;
        if (!LevelData.isWall(Std.int(pl.x), Std.int(ny))) pl.y = ny;
    }

    function shoot():Void {
        if (gameOver) return;
        
        // Check if weapon can fire (handles its own fire rate)
        if (!weapon.canFire()) return;
        
        // Fire the Light Blaster weapon
        var newBullets = weapon.fire();
        for (bullet in newBullets) {
            bullets.push(bullet);
            add(bullet);
        }
        
        // Keep the hit detection with raycasting (instant hit)
        var idx = pickEnemyInCrosshair();
        if (idx >= 0) {
            em.hitEnemy(idx);
            rc.flash = 0.25;
        }
        
        // gun.shootRecoil(); // Old gun system - commented out
    }

    function pickEnemyInCrosshair():Int {
        var cone:Float = 0.06;
        var hit = -1;
        var minDist = 999.0;
        var px = pl.x, py = pl.y, pa = pl.a;

        for (i in 0...em.list.length) {
            var e = em.list[i];
            if (!e.alive) continue;
			var dx = e.worldX - px;
			var dy = e.worldY - py;
            var dist = Math.sqrt(dx * dx + dy * dy);
            var ang = Math.atan2(dy, dx) - pa;
            while (ang < -Math.PI) ang += 2 * Math.PI;
            while (ang > Math.PI) ang -= 2 * Math.PI;
			if (Math.abs(ang) < cone && dist < minDist && hasLineOfSight(px, py, e.worldX, e.worldY))
			{
                minDist = dist;
                hit = i;
            }
        }
        return hit;
    }

    function hasLineOfSight(x0:Float, y0:Float, x1:Float, y1:Float):Bool {
        var dx = x1 - x0;
        var dy = y1 - y0;
        var steps = Std.int(Math.max(Math.abs(dx), Math.abs(dy)) * 20);
        if (steps < 1) steps = 1;
        var sx = dx / steps;
        var sy = dy / steps;
        var x = x0;
        var y = y0;
        for (i in 0...steps) {
            x += sx;
            y += sy;
            if (LevelData.isWall(Std.int(x), Std.int(y))) return false;
        }
        return true;
    }
	/**
	 * Position enemies as billboards (2D sprites that face the camera)
	 * based on player position and viewing angle
	 */
	function updateEnemyBillboards(px:Float, py:Float, pa:Float):Void
	{
		var W = GameConfig.SCREEN_W;
		var H = GameConfig.SCREEN_H;
		var halfFov = GameConfig.FOV / 2;

		for (e in em.list)
		{
			// Calculate enemy position relative to player
			var dx = e.worldX - px;
			var dy = e.worldY - py;
			var dist = Math.sqrt(dx * dx + dy * dy);

			// Calculate angle to enemy relative to player's view
			var angle = Math.atan2(dy, dx) - pa;

			// Normalize angle to -PI to PI
			while (angle < -Math.PI)
				angle += 2 * Math.PI;
			while (angle > Math.PI)
				angle -= 2 * Math.PI;

			// Check if enemy is within field of view
			if (angle < -halfFov || angle > halfFov)
			{
				e.visible = false;
				continue;
			}
            
			// Check if enemy is behind walls (use raycaster's zbuffer)
			var screenX = Std.int((angle + halfFov) / GameConfig.FOV * W);
			if (screenX >= 0 && screenX < W && dist >= rc.zbuf[screenX])
			{
				e.visible = false;
				continue;
			}

			// Calculate billboard size based on distance
			var scale = (H / dist) / 128.0; // 128 is the frame height
			if (scale < 0.1)
				scale = 0.1; // Minimum scale
			if (scale > 4.0)
				scale = 4.0; // Maximum scale

			e.scale.set(scale, scale);

			// Position on screen
			e.x = (angle + halfFov) / GameConfig.FOV * W - (e.width * scale) / 2;
			e.y = (H / 2) - (e.height * scale) / 2;

			// Apply visual offsets (breathing effect)
			e.x += e.visualOffsetX * W;
			e.y += e.visualOffsetY * H;

			// Apply flash/fade effects
			if (e.flash > 0)
			{
				e.alpha = 1.0;
				e.color = 0xFFFFFF; // White flash
			}
			else if (!e.alive)
			{
				e.alpha = e.fade;
				e.color = 0xFFFFFF;
			}
			else
			{
				e.alpha = 1.0;
				e.color = 0xFFFFFF;
			}

			e.visible = true;
		}
	}
}
// ENSURE: enemies added after raycaster so enemies render on top of background.
