package entities;

import Assets;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;

class WeaponLightBlaster extends FlxSprite
{
	// Light Blaster stats
	public var damage:Int = 25;
	public var fireRate:Float = 0.2; // Time between shots
	public var ammo:Int = 6; // Clip size
	public var maxAmmo:Int = 24; // Reserve ammo
	public var reloadTime:Float = 1.0; // Reload duration
	public var spread:Float = 2.0; // Accuracy in degrees
	public var isAutomatic:Bool = false; // Semi-automatic
	
	private var lastFireTime:Float = 0;
	private var isReloading:Bool = false;
	private var reloadStartTime:Float = 0;
	private var baseX:Float;
	private var baseY:Float;
	
	public function new(x:Float, y:Float)
	{
		super(x, y);
		
		baseX = x;
		baseY = y;
		
		// Load Light Blaster graphic
		loadGraphic(Assets.weaponGraphics[0]); // blaster-a.png
		
		// Scale weapon for visibility
		scale.set(6.0, 6.0);
		updateHitbox();
		
		// Enable pixel-perfect rendering for crisp weapon sprites
		antialiasing = false;
		pixelPerfectRender = true;
		
		// Flip weapon horizontally for proper FPS view
		flipX = true;
		
		// Ensure weapon stays on screen and doesn't scroll
		scrollFactor.set(0, 0);
	}
	
	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		
		// Handle reloading
		if (isReloading)
		{
			if (FlxG.game.ticks - reloadStartTime > reloadTime * 1000)
			{
				finishReload();
			}
		}
		
		// Weapon sway - minimal mouse movement tracking
		var targetX = baseX + (FlxG.mouse.x - FlxG.width/2) * 0.01;
		var targetY = baseY + (FlxG.mouse.y - FlxG.height/2) * 0.008;
		
		x += (targetX - x) * elapsed * 6;
		y += (targetY - y) * elapsed * 6;
		angle += (0 - angle) * elapsed * 12;
	}
	
	public function canFire():Bool
	{
		if (isReloading) return false;
		if (ammo <= 0) return false;
		
		var timeSinceLastFire = (FlxG.game.ticks - lastFireTime) / 1000;
		return timeSinceLastFire >= fireRate;
	}
	
	public function fire():Array<BulletLightBlaster>
	{
		if (!canFire())
		{
			// Play empty click sound if trying to fire with no ammo
			if (ammo <= 0 && !isReloading)
			{
				FlxG.sound.play("assets/sounds/empty_click.mp3", 0.4); // 40% volume
			}
			return [];
		}
		
		ammo--;
		lastFireTime = FlxG.game.ticks;
		
		// Weapon recoil animation
		x += 15; // Recoil distance
		y += 7.5; // Half of recoil
		angle = -5;
		
		// Create bullet with random spread
		var bullets:Array<BulletLightBlaster> = [];
		var spreadAngle = FlxG.random.float(-spread/2, spread/2);
		var bullet = new BulletLightBlaster(
			FlxG.width/2, 
			FlxG.height/2, 
			spreadAngle,
			damage
		);
		bullets.push(bullet);
		
		// Create muzzle flash
		createMuzzleFlash();
		
		return bullets;
	}
	
	private function createMuzzleFlash():Void
	{
		var muzzleFlash = new FlxSprite(x + width * 0.8, y + height * 0.3);
		muzzleFlash.loadGraphic(Assets.muzzleFlashGraphic); // smoke.png
		muzzleFlash.scale.set(2.0, 2.0);
		muzzleFlash.updateHitbox();
		FlxG.state.add(muzzleFlash);
		
		// Fade out muzzle flash
		FlxTween.tween(muzzleFlash, {alpha: 0}, 0.1, {
			onComplete: function(_) {
				muzzleFlash.kill();
			}
		});
	}
	
	public function reload():Bool
	{
		if (isReloading || ammo == 6)
			return false; // 6 = max clip size
		
		var ammoNeeded = 6 - ammo;
		if (maxAmmo <= 0) return false;
		
		isReloading = true;
		reloadStartTime = FlxG.game.ticks;
		
		// Weapon reload animation - dip down and back up
		FlxTween.tween(this, {y: baseY - 50}, reloadTime * 0.3, {
			onComplete: function(_) {
				FlxTween.tween(this, {y: baseY}, reloadTime * 0.7);
			}
		});
		
		return true;
	}
	
	private function finishReload():Void
	{
		var ammoNeeded = 6 - ammo; // 6 = max clip size
		var ammoToAdd = Std.int(Math.min(ammoNeeded, maxAmmo));
		
		ammo += ammoToAdd;
		maxAmmo -= ammoToAdd;
		isReloading = false;
	}
	
	public function getAmmoString():String
	{
		return ammo + "/" + maxAmmo;
	}
	
	public function getWeaponName():String
	{
		return "LIGHT BLASTER";
	}
}

