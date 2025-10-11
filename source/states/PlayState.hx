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
import ui.HUD;
import ui.MiniMap;

class PlayState extends FlxState {
    var rc:Raycaster;
    var pl:Player;
    var em:EnemyManager;
    var hud:HUD;
    var crosshair:FlxSprite;
	var mini:MiniMap;
    
    // 🎯 Light Blaster weapon system
    var weapon:WeaponLightBlaster;
    var bullets:Array<BulletLightBlaster> = [];

	var health:Int = 100;
    var timeLeft:Float = GameConfig.TIMER_START;
	var gameOver:Bool = false;
    var overlay:FlxText;
	var startPrompt:FlxText;
	var gameStarted:Bool = false;

    var camBobTimer:Float = 0;
	var mouseHideCallback:Void->Void;

    override public function create():Void {
        super.create();

        // 🎯 Load assets FIRST before creating any sprites
        Assets.loadLightBlasterAssets();

		// Stop menu music and start gameplay music
		if (FlxG.sound.music != null)
		{
			FlxG.sound.music.stop();
		}

		// Play background music for gameplay
		try
		{
			FlxG.sound.playMusic("assets/music/bgm.mp3", 0.5, true);
		}
		catch (e:Dynamic)
		{
			trace("Could not load gameplay music: " + e);
		}

        FlxG.mouse.visible = false;
        FlxG.mouse.useSystemCursor = false;
		// Store callback so we can remove it later
		mouseHideCallback = () -> FlxG.mouse.visible = false;
		FlxG.signals.postStateSwitch.add(mouseHideCallback);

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
        } else {
            // Fallback if image not found
            crosshair.makeGraphic(4, 4, 0xffffffff);
            crosshair.x = (GameConfig.SCREEN_W - crosshair.width) / 2;
			crosshair.y = (GameConfig.SCREEN_H - crosshair.height) / 2;
        }
        
        crosshair.scrollFactor.set(0, 0); // Don't scroll with camera
        crosshair.cameras = [FlxG.camera]; // Always visible on top
        add(crosshair);

        overlay = new FlxText(0, GameConfig.SCREEN_H / 2 - 40, GameConfig.SCREEN_W, "");
        overlay.setFormat(null, 28, 0xffffffff, "center");
        overlay.scrollFactor.set(0, 0);
        overlay.alpha = 0;
        add(overlay);
		// Start prompt - shows until first click
		startPrompt = new FlxText(0, GameConfig.SCREEN_H / 2 - 20, GameConfig.SCREEN_W, "CLICK TO START PLAYING");
		startPrompt.setFormat(null, 24, 0xff00ff00, "center");
		startPrompt.setBorderStyle(OUTLINE, 0xff000000, 2);
		startPrompt.scrollFactor.set(0, 0);
		add(startPrompt);

        // 🗺️ minimap
        mini = new MiniMap(map, 140, 4);
        add(mini);

        
        // 🎯 Light Blaster weapon system
        weapon = new WeaponLightBlaster(
		GameConfig.SCREEN_W / 2 + 100, // Move right (smaller offset)
			GameConfig.SCREEN_H - 325 // Move down (less negative offset)
        );
        add(weapon);

        Lib.current.stage.addEventListener(MouseEvent.MOUSE_DOWN, onMouseDown);
        Lib.current.stage.addEventListener(KeyboardEvent.KEY_DOWN, onKeyDown);
    }

    override public function destroy():Void {
        super.destroy();
        Lib.current.stage.removeEventListener(MouseEvent.MOUSE_DOWN, onMouseDown);
        Lib.current.stage.removeEventListener(KeyboardEvent.KEY_DOWN, onKeyDown);
		// Remove the mouse hide callback to prevent it from affecting other states
		if (mouseHideCallback != null)
		{
			FlxG.signals.postStateSwitch.remove(mouseHideCallback);
		}
    }

    function onKeyDown(e:KeyboardEvent):Void {
        if (e.keyCode == 82) {
            // R key - reload weapon or reset game
            if (!gameOver && weapon != null) {
                weapon.reload();
            } else {
				e.preventDefault();
                FlxG.resetState();
            }
        }
		if (e.keyCode == 77)
		{
			// M key - return to main menu when game is over
			if (gameOver)
			{
				e.preventDefault();
				// Stop gameplay music
				if (FlxG.sound.music != null)
				{
					FlxG.sound.music.stop();
				}
				// Disable mouse lock before returning to menu
				MouseLock.disable();
				// Make mouse visible and use system cursor
				FlxG.mouse.visible = true;
				FlxG.mouse.useSystemCursor = true;
				FlxG.switchState(MenuState.new);
			}
		}
    }

	function onMouseDown(_):Void
	{
		// Hide start prompt on first click
		if (!gameStarted)
		{
			gameStarted = true;
			if (startPrompt != null)
			{
				remove(startPrompt);
				startPrompt = null;
			}
			return; // Don't shoot on the first click
		}
		shoot();
	}

    override public function update(elapsed:Float):Void {
        super.update(elapsed);

        if (overlay.alpha < 1 && gameOver) overlay.alpha += elapsed * 1.5;
		// Check for M key to return to menu when game is over
		if (gameOver && FlxG.keys.justPressed.M)
		{
			// Stop gameplay music
			if (FlxG.sound.music != null)
			{
				FlxG.sound.music.stop();
			}
			// Disable mouse lock before returning to menu
			MouseLock.disable();
			// Make mouse visible and use system cursor
			FlxG.mouse.visible = true;
			FlxG.mouse.useSystemCursor = true;
			FlxG.switchState(MenuState.new);
			return;
		}
        
        if (gameOver) return;
		// Don't update game logic until player clicks to start
		if (!gameStarted)
			return;

        timeLeft -= elapsed;
        if (timeLeft <= 0) {
            timeLeft = 0;
            gameOver = true;
			overlay.text = "TIME OVER\nPress R to restart\nPress M for Main Menu";
        }

        var mdx = MouseLock.getDX();
        pl.a += mdx * 0.0025;

		// Check for sprint (Shift key)
		var isSprinting = FlxG.keys.pressed.SHIFT;
		var sprintMultiplier = isSprinting ? GameConfig.SPRINT_MULTIPLIER : 1.0;
		var spd = GameConfig.MOVE_SPEED * elapsed * sprintMultiplier;
        
        var mx = 0.0;
        var my = 0.0;
        if (FlxG.keys.pressed.W) { mx += Math.cos(pl.a) * spd; my += Math.sin(pl.a) * spd; }
        if (FlxG.keys.pressed.S) { mx -= Math.cos(pl.a) * spd; my -= Math.sin(pl.a) * spd; }
        if (FlxG.keys.pressed.A) { mx += Math.cos(pl.a - Math.PI / 2) * spd; my += Math.sin(pl.a - Math.PI / 2) * spd; }
        if (FlxG.keys.pressed.D) { mx += Math.cos(pl.a + Math.PI / 2) * spd; my += Math.sin(pl.a + Math.PI / 2) * spd; }

        tryMove(mx, my);

		// camera bob - faster when sprinting
        var moving = (FlxG.keys.pressed.W || FlxG.keys.pressed.A || FlxG.keys.pressed.S || FlxG.keys.pressed.D);
		var bobSpeed = isSprinting ? 9 : 6; // faster bob when sprinting
		if (moving)
			camBobTimer += elapsed * bobSpeed;
		else
			camBobTimer *= 0.9;
        FlxG.camera.y = Math.sin(camBobTimer) * 3;
        FlxG.camera.x = Math.cos(camBobTimer * 0.5) * 2;

		// Update enemies and receive damage
		var damage = em.update(elapsed, pl.x, pl.y);
		if (damage > 0)
		{
			health -= Std.int(Math.ceil(damage));
			if (health < 0)
				health = 0;

			// Check if player died
			if (health <= 0 && !gameOver)
			{
				gameOver = true;
				overlay.text = "YOU DIED\nPress R to restart\nPress M for Main Menu";
			}
		}

        if (!gameOver && em.living() == 0) {
            gameOver = true;
			overlay.text = "YOU WIN\nPress R to restart\nPress M for Main Menu";
        }

        rc.renderScene(pl.x, pl.y, pl.a, em.list);
		// Position enemies as billboards on screen
		updateEnemyBillboards(pl.x, pl.y, pl.a);
        
        hud.updateHUD(health, em.living(), timeLeft, weapon.getAmmoString());
		mini.render(pl.x, pl.y, pl.a, em.list);
        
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
		// Check wall collision
		var canMoveX = !LevelData.isWall(Std.int(nx), Std.int(pl.y));
		var canMoveY = !LevelData.isWall(Std.int(pl.x), Std.int(ny));

		// Check enemy collision
		if (canMoveX)
			canMoveX = !checkEnemyCollision(nx, pl.y);
		if (canMoveY)
			canMoveY = !checkEnemyCollision(pl.x, ny);

		if (canMoveX)
			pl.x = nx;
		if (canMoveY)
			pl.y = ny;
	}

	// Check if player would collide with any living enemy at given position
	function checkEnemyCollision(px:Float, py:Float):Bool
	{
		var playerRadius = 0.3; // Player collision radius
		var enemyRadius = 0.4; // Enemy collision radius

		for (enemy in em.list)
		{
			if (!enemy.alive)
				continue; // Skip dead enemies

			var dx = px - enemy.worldX;
			var dy = py - enemy.worldY;
			var dist = Math.sqrt(dx * dx + dy * dy);

			// Check if distance is less than combined radii
			if (dist < playerRadius + enemyRadius)
			{
				return true; // Collision detected
			}
		}

		return false; // No collision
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
        
        // Play fire sound when shooting
        FlxG.sound.play("assets/sounds/lmg_fire01.mp3", 0.4); // 40% volume
        
        // Keep the hit detection with raycasting (instant hit)
        var idx = pickEnemyInCrosshair();
        if (idx >= 0) {
            em.hitEnemy(idx);
            rc.flash = 0.25;
        }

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
            
			// Check if enemy is behind walls using line of sight
			if (!hasLineOfSight(px, py, e.worldX, e.worldY))
			{
				e.visible = false;
				continue;
			}

		// Progressive distance-based scaling with multiple breakpoints
			var maxScale = 3.0; // Maximum scale at closest range
		var minScale = 0.8; // Minimum scale when very far away
		var maxDistance = 10.0; // Base distance
		
		// Define distance breakpoints
		var dist_quarter = maxDistance / 4.0;  // 2.5 - closest breakpoint
		var dist_third = maxDistance / 3.0;    // ~3.33 - medium-close breakpoint
		var dist_half = maxDistance / 2.0;     // 5.0 - medium breakpoint
		var dist_max = maxDistance;            // 10.0 - far breakpoint
		var dist_max_plus_half = maxDistance * 1.5;  // 15.0 - very far breakpoint
		var dist_max_plus_full = maxDistance * 2.0;  // 20.0 - extremely far breakpoint
		
		// Define scale values at each breakpoint
			var scale_at_quarter = maxScale; // 3.0 at closest
		var scale_at_third = 2.5;              // 2.5 at medium-close
		var scale_at_half = 1.5;               // 1.5 at medium
			var scale_at_max = 1.0; // 1.0 at far (10.0)
			var scale_at_max_plus_half = 0.8; // 0.8 at very far (15.0)
		
		// Calculate scale based on distance with progressive tiers
		var scale:Float;
		if (dist <= dist_quarter)
		{
			// Very close: maintain maximum scale
			scale = maxScale;
		}
		else if (dist <= dist_third)
		{
			// Between quarter and third: interpolate from maxScale to scale_at_third
			var progress = (dist - dist_quarter) / (dist_third - dist_quarter);
			scale = maxScale - (maxScale - scale_at_third) * progress;
		}
		else if (dist <= dist_half)
		{
			// Between third and half: interpolate from scale_at_third to scale_at_half
			var progress = (dist - dist_third) / (dist_half - dist_third);
			scale = scale_at_third - (scale_at_third - scale_at_half) * progress;
		}
		else if (dist <= dist_max)
		{
			// Between half and max: interpolate from scale_at_half to scale_at_max
			var progress = (dist - dist_half) / (dist_max - dist_half);
			scale = scale_at_half - (scale_at_half - scale_at_max) * progress;
		}
		else if (dist <= dist_max_plus_half)
		{
			// Step 1 beyond maxDistance: interpolate from scale_at_max to scale_at_max_plus_half
			var progress = (dist - dist_max) / (dist_max_plus_half - dist_max);
			scale = scale_at_max - (scale_at_max - scale_at_max_plus_half) * progress;
		}
		else if (dist <= dist_max_plus_full)
		{
			// Step 2 beyond maxDistance: interpolate from scale_at_max_plus_half to minScale
			var progress = (dist - dist_max_plus_half) / (dist_max_plus_full - dist_max_plus_half);
			scale = scale_at_max_plus_half - (scale_at_max_plus_half - minScale) * progress;
		}
		else
		{
			// Extremely far: maintain minimum scale
			scale = minScale;
		}
		
		// Ensure scale stays within bounds
		if (scale < minScale)
			scale = minScale;
		if (scale > maxScale)
			scale = maxScale;

			e.scale.set(scale, scale);

			// Position on screen - center the enemy at crosshair level
			// Since origin is set to center, x,y represents the center of the sprite

			// Horizontal: position center based on view angle
			e.x = (angle + halfFov) / GameConfig.FOV * W;
		
			// Vertical: center at screen center (crosshair level)
			// Fixed offset that keeps enemies centered regardless of size
			var verticalOffset = 50.0; // Fixed offset for all sizes
			e.y = H / 2 - verticalOffset;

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
