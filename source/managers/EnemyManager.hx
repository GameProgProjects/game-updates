package managers;

import Assets;
import Math;
import core.GameConfig;
import core.LevelData;
import core.LevelData;
import entities.Enemy;
import flixel.FlxG;
class EnemyManager {
    public var list:Array<Enemy>;

    public function new() list = [];

    public function loadFromMap(map:Array<String>, minEnemies:Int = 5):Void {
        list = [];
        var positions = [];

		// First, collect all valid empty positions
		var validPositions = [];
		for (y in 0...map.length)
		{
			for (x in 0...map[y].length)
			{
				// Check if this is a valid empty space (not wall, not outside bounds)
				if (!LevelData.isWall(x, y) && isValidEmptySpace(map, x, y))
				{
					validPositions.push({x: x + 0.5, y: y + 0.5});
				}
			}
		}

		// Add enemies from 'E' markers first
		for (y in 0...map.length)
			for (x in 0...map[y].length)
				if (map[y].charAt(x) == 'E' && !LevelData.isWall(x, y))
                    positions.push({ x:x + 0.5, y:y + 0.5 });

		// Fill remaining slots with random valid positions
		var attempts = 0;
		while (positions.length < minEnemies && attempts < 1000)
		{
			attempts++;
			if (validPositions.length > 0)
			{
				var randomPos = validPositions[Std.random(validPositions.length)];
				// Check if this position is not too close to existing enemies
				var tooClose = false;
				for (existing in positions)
				{
					var dx = randomPos.x - existing.x;
					var dy = randomPos.y - existing.y;
					var dist = Math.sqrt(dx * dx + dy * dy);
					if (dist < 2.0)
					{ // Minimum distance between enemies
						tooClose = true;
						break;
					}
				}
				if (!tooClose)
				{
					positions.push(randomPos);
				}
			}
        }

        for (p in positions)
            list.push(new Enemy(p.x, p.y));
    }

	// Helper function to check if a position is a valid empty space
	function isValidEmptySpace(map:Array<String>, x:Int, y:Int):Bool
	{
		// Check bounds
		if (x < 1 || y < 1 || x >= map[0].length - 1 || y >= map.length - 1)
		{
			return false;
		}

		// Check that it's not a wall
		if (LevelData.isWall(x, y))
		{
			return false;
		}

		// Check surrounding 3x3 area to ensure it's not too close to walls
		for (dy in -1...2)
		{
			for (dx in -1...2)
			{
				if (LevelData.isWall(x + dx, y + dy))
				{
					return false;
				}
			}
		}

		return true;
	}

	public function update(elapsed:Float, px:Float, py:Float):Float
	{
        var time = FlxG.game.ticks / 60.0;
		var totalDamage:Float = 0;
        
        for (e in list) {
            if (!e.alive && e.fade <= 0) continue;

			var dx = px - e.worldX;
			var dy = py - e.worldY;
            var dist = Math.sqrt(dx * dx + dy * dy);

			// Check if player is in attack range (2 * midDistance)
			// Assuming midDistance is around 5, so attack range is ~10
			var attackRange = 10.0;
			if (e.alive && dist <= attackRange)
			{
				// Only attack if there's line of sight (no walls blocking)
				if (hasLineOfSight(e.worldX, e.worldY, px, py))
				{
					e.startAttack();

					// Damage is now handled when animation finishes (see below)
				}
			}

			// === NO MOVEMENT - enemies stay in place ===
			var moved = false;
			// Enemies don't move toward player, they stay stationary and just animate

			// Update animation based on movement state
			e.updateAnimationState(moved);

			if (e.flash > 0)
				e.flash -= elapsed * 2;
            if (!e.alive && e.fade > 0) e.fade -= elapsed * 0.8;
            if (e.fade < 0) e.fade = 0;
			// Check if enemy just finished attack animation and should deal damage
			if (!e.isAttacking && e.hasDealtDamageThisAttack)
			{
				// Enemy just finished attack animation, deal damage
				totalDamage += 20.0;
				e.hasDealtDamageThisAttack = false; // Mark damage as dealt
			}
		}
		return totalDamage;
    }

    public function hitEnemy(index:Int):Void {
        if (index < 0 || index >= list.length) return;
        var e = list[index];
        if (!e.alive) return;

		e.takeDamage(); // Use the Enemy's takeDamage method to trigger death animation
        e.flash = 1.0;
        e.fade = 1.0;
        
        // Play grunt sound when enemy is hit
        FlxG.sound.play("assets/sounds/grunt1-68324.mp3", 0.9); // 90% volume
    }

    public function living():Int {
        var n = 0;
        for (e in list) if (e.alive) n++;
        return n;
    }
	/** Check if there's a clear line of sight between two points (no walls) */
	function hasLineOfSight(x0:Float, y0:Float, x1:Float, y1:Float):Bool
	{
		var dx = x1 - x0;
		var dy = y1 - y0;
		var steps = Std.int(Math.max(Math.abs(dx), Math.abs(dy)) * 20);
		if (steps < 1)
			steps = 1;
		var sx = dx / steps;
		var sy = dy / steps;
		var x = x0;
		var y = y0;
		for (i in 0...steps)
		{
			x += sx;
			y += sy;
			if (LevelData.isWall(Std.int(x), Std.int(y)))
				return false;
		}
		return true;
	}
}

