package managers;

import Math;
import core.LevelData;
import entities.Enemy;
import flixel.FlxG;

class EnemyManager {
    public var list:Array<Enemy>;

    public function new() list = [];

    public function loadFromMap(map:Array<String>, minEnemies:Int = 5):Void {
        list = [];
        var positions = [];

        for (y in 0...map.length)
            for (x in 0...map[y].length)
                if (map[y].charAt(x) == 'E')
                    positions.push({ x:x + 0.5, y:y + 0.5 });

        while (positions.length < minEnemies) {
            var rx = 1 + Std.random(map[0].length - 2);
            var ry = 1 + Std.random(map.length - 2);
            if (!LevelData.isWall(rx, ry))
                positions.push({ x:rx + 0.5, y:ry + 0.5 });
        }

        for (p in positions)
            list.push(new Enemy(p.x, p.y));
    }

    public function update(elapsed:Float, px:Float, py:Float):Void {
        var time = FlxG.game.ticks / 60.0;
        for (e in list) {
            if (!e.alive && e.fade <= 0) continue;

			// Track previous position to detect movement
			var oldX = e.worldX;
			var oldY = e.worldY;

			var dx = px - e.worldX;
			var dy = py - e.worldY;
            var dist = Math.sqrt(dx * dx + dy * dy);

            // === collision-safe movement ===
			var moved = false;
            if (e.alive && dist > 0.6) {
                var spd = 0.35 * elapsed;
				var nx = e.worldX + (dx / dist) * spd;
				var ny = e.worldY + (dy / dist) * spd;

                // wall collision checks
				if (!LevelData.isWall(Std.int(nx), Std.int(e.worldY)))
				{
					e.worldX = nx;
					moved = true;
				}
				if (!LevelData.isWall(Std.int(e.worldX), Std.int(ny)))
				{
					e.worldY = ny;
					moved = true;
				}
            }

			// Update animation based on movement state
			e.updateAnimationState(moved);

            // slight breathing / head drift
            e.visualOffsetX = Math.sin(time + e.drift) * 0.02;
            e.visualOffsetY = Math.cos(time + e.drift) * 0.02;

            if (e.flash > 0) e.flash -= elapsed * 2;
            if (!e.alive && e.fade > 0) e.fade -= elapsed * 0.8;
            if (e.fade < 0) e.fade = 0;
        }
    }

    public function hitEnemy(index:Int):Void {
        if (index < 0 || index >= list.length) return;
        var e = list[index];
        if (!e.alive) return;

		e.takeDamage(); // Use the Enemy's takeDamage method to trigger death animation
        e.flash = 1.0;
        e.fade = 1.0;
    }

    public function living():Int {
        var n = 0;
        for (e in list) if (e.alive) n++;
        return n;
    }
}

