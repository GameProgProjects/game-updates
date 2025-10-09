package core;

import flixel.FlxG;
import flixel.FlxSprite;
import openfl.display.BitmapData;
import openfl.geom.Rectangle;
import Math;
import entities.Enemy;

class Raycaster extends FlxSprite {
    public var map:Array<String>;
    public var zbuf:Array<Float>;
    var bmd:BitmapData;
    public var flash:Float = 0;

    public function new(map:Array<String>) {
        super();
        this.map = map;
        makeGraphic(GameConfig.SCREEN_W, GameConfig.SCREEN_H, 0x00000000, true);
        bmd = pixels;
        zbuf = [for (_ in 0...GameConfig.SCREEN_W) 999.0];
        scrollFactor.set(0, 0);
    }

    inline function shade(col:Int, d:Float):Int {
        var f = 1.0 - Math.min(1.0, d / GameConfig.MAX_DIST);
        if (flash > 0) f = Math.min(1.0, f + 0.35);
        var r = Std.int(((col >> 16) & 0xff) * f);
        var g = Std.int(((col >> 8) & 0xff) * f);
        var b = Std.int((col & 0xff) * f);
        return (0xff << 24) | (r << 16) | (g << 8) | b;
    }

    public function renderScene(px:Float, py:Float, pa:Float, enemies:Array<Enemy>):Void {
        var W = GameConfig.SCREEN_W;
        var H = GameConfig.SCREEN_H;
        var half = H >> 1;

        bmd.lock();
        // ceiling + floor
        bmd.fillRect(new Rectangle(0, 0, W, half), GameConfig.COL_CEIL);
        bmd.fillRect(new Rectangle(0, half, W, half), GameConfig.COL_FLOOR);

        var halfFov = GameConfig.FOV * 0.5;
        var planeX = Math.cos(pa + Math.PI / 2) * Math.tan(halfFov);
        var planeY = Math.sin(pa + Math.PI / 2) * Math.tan(halfFov);
        var dirX = Math.cos(pa);
        var dirY = Math.sin(pa);

        // ─── WALLS ─────────────────────────────────────────────
        for (xpix in 0...W) {
            var camX = (2 * xpix / W) - 1;
            var rayDirX = dirX + planeX * camX;
            var rayDirY = dirY + planeY * camX;

            var mapX = Std.int(px);
            var mapY = Std.int(py);
            var deltaDistX = (rayDirX == 0) ? 1e30 : Math.abs(1 / rayDirX);
            var deltaDistY = (rayDirY == 0) ? 1e30 : Math.abs(1 / rayDirY);

            var stepX = 0, stepY = 0;
            var sideDistX = 0.0, sideDistY = 0.0;

            if (rayDirX < 0) { stepX = -1; sideDistX = (px - mapX) * deltaDistX; }
            else { stepX = 1; sideDistX = (mapX + 1.0 - px) * deltaDistX; }
            if (rayDirY < 0) { stepY = -1; sideDistY = (py - mapY) * deltaDistY; }
            else { stepY = 1; sideDistY = (mapY + 1.0 - py) * deltaDistY; }

            var hit = false;
            var side = 0;
            while (!hit) {
                if (sideDistX < sideDistY) { sideDistX += deltaDistX; mapX += stepX; side = 0; }
                else { sideDistY += deltaDistY; mapY += stepY; side = 1; }
                if (LevelData.isWall(mapX, mapY)) hit = true;
                if (mapX < 0 || mapY < 0 || mapY >= map.length || mapX >= map[0].length) hit = true;
            }

            var perpWallDist = (side == 0)
                ? (mapX - px + (1 - stepX) / 2) / (rayDirX == 0 ? 1e-6 : rayDirX)
                : (mapY - py + (1 - stepY) / 2) / (rayDirY == 0 ? 1e-6 : rayDirY);
            if (perpWallDist < 0.0001) perpWallDist = 0.0001;

            var lineH = Std.int(H / perpWallDist);
            if (lineH > H) lineH = H;
            var startY = (-lineH / 2 + half);
            var endY = (lineH / 2 + half);
            if (startY < 0) startY = 0;
            if (endY >= H) endY = H - 1;

            var wallCol = shade(GameConfig.COL_WALL, perpWallDist);
            bmd.fillRect(new Rectangle(xpix, startY, 1, endY - startY + 1), wallCol);

            zbuf[xpix] = perpWallDist;
        }

        // ─── ENEMIES ──────────────────────────────────────────
        var sprites = [];
        for (e in enemies) if (e.alive) sprites.push({ e:e, d: Math.pow(e.x - px, 2) + Math.pow(e.y - py, 2) });
        sprites.sort(function(a, b) return Reflect.compare(b.d, a.d));

        var time = FlxG.game.ticks / 20.0;
        for (s in sprites) {
            var e = s.e;
            var dx = e.x - px;
            var dy = e.y - py;
            var dist = Math.sqrt(dx * dx + dy * dy);
            var angle = Math.atan2(dy, dx) - pa;
            while (angle < -Math.PI) angle += 2 * Math.PI;
            while (angle > Math.PI) angle -= 2 * Math.PI;

            var halfF = GameConfig.FOV / 2;
            if (angle < -halfF || angle > halfF) continue;

            // breathing/pulse animation
            var pulse = 0.9 + 0.1 * Math.sin(time + e.drift);
            var size = Std.int((H / dist) * pulse);
            var sx = Std.int((angle + halfF) / GameConfig.FOV * W) - Std.int(size / 2);
            var sy = (H >> 1) - Std.int(size / 2);
            var bodyW = Std.int(size * 0.7);

            for (x in sx...(sx + bodyW)) {
                if (x < 0 || x >= W || dist >= zbuf[x]) continue;

                var rel = Math.abs((x - (sx + bodyW / 2)) / (bodyW / 2));
                var glow = 1.0 - rel * 0.8; // round glow effect
                var base = GameConfig.COL_ENEMY;
                var r = ((base >> 16) & 0xff);
                var g = ((base >> 8) & 0xff);
                var b = (base & 0xff);

                // hit flash (fade out when dying)
                var flashF = e.alive ? e.flash : e.fade;
                var f = (1.0 - Math.min(1.0, dist / GameConfig.MAX_DIST)) * glow + flashF;

                var rr = Std.int(Math.min(255, r * f));
                var gg = Std.int(Math.min(255, g * f));
                var bb = Std.int(Math.min(255, b * f));

                var col = (0xff << 24) | (rr << 16) | (gg << 8) | bb;
                bmd.fillRect(new Rectangle(x, sy, 1, size), col);
            }

            // fade/decrease flash timers
            if (e.flash > 0) e.flash -= 0.05;
            if (!e.alive) {
                e.fade -= 0.02;
                if (e.fade < 0) e.fade = 0;
            }
        }

        bmd.unlock();
        dirty = true;
        flash -= 0.05;
        if (flash < 0) flash = 0;
    }
}

