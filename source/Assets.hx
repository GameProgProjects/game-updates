package;

import flixel.FlxG;
import flixel.graphics.FlxGraphic;

/**
 * Static assets manager for Light Blaster weapon system
 * 
 * This class holds all graphics needed for the Light Blaster weapon.
 * Initialize this class before creating any WeaponLightBlaster instances.
 */
class Assets
{
	// Weapon graphics array (index 0 = Light Blaster)
	public static var weaponGraphics:Array<FlxGraphic>;
	
	// Muzzle flash graphic
	public static var muzzleFlashGraphic:FlxGraphic;
	
	// Bullet graphic
	public static var bulletGraphic:FlxGraphic;
	
	// Crosshair graphic
	public static var crosshairGraphic:FlxGraphic;
	
	// Wall texture graphics
	public static var brickTexture:FlxGraphic;
	
	// Sky and grass textures for ceiling and floor
	public static var skyTexture:FlxGraphic;
	public static var grassTexture:FlxGraphic;
	
	// Grunt sound for enemy hits
	public static var gruntSound:String = "assets/sounds/grunt1-68324.mp3";
	
	// Fire sound for weapon shooting
	public static var fireSound:String = "assets/sounds/lmg_fire01.mp3";
	
	// Ouch sound for when player takes damage
	public static var ouchSound:String = "assets/sounds/ouch.mp3";

	// Gun shot sound for when enemies shoot at player
	public static var gunShotCloseSound:String = "assets/sounds/gun-shot-close.mp3";

	// Game over sounds
	public static var sadSound:String = "assets/sounds/sad.mp3"; // Loss screen sound
	public static var congSound:String = "assets/sounds/cong.mp3"; // Win screen sound
	
	/**
	 * Load all Light Blaster assets
	 * Call this once during game initialization (e.g., in PlayState.create())
	 * 
	 * @param weaponPath Path to blaster-a.png (default: "assets/images/blaster-a.png")
	 * @param smokePath Path to smoke.png (default: "assets/images/smoke.png")
	 * @param bulletPath Path to bullet-foam.png (default: "assets/images/bullet-foam.png")
	 * @param crosshairPath Path to crosshair.png (default: "assets/images/crosshair006.png")
	 * @param brickPath Path to brick texture (default: "assets/images/BRICKS.png")
	 * @param skyPath Path to sky texture (default: "assets/images/sky.jpg")
	 * @param grassPath Path to grass texture (default: "assets/images/grass.jpg")
	 */
	public static function loadLightBlasterAssets(
		weaponPath:String = "assets/images/blaster-a.png",
		smokePath:String = "assets/images/smoke.png",
		bulletPath:String = "assets/images/bullet-foam.png",
		crosshairPath:String = "assets/images/crosshair006.png",
			brickPath:String = "assets/images/BRICKS.png",
		skyPath:String = "assets/images/sky.jpg", grassPath:String = "assets/images/grass.jpg"
	):Void
	{
		// Initialize array if not already done
		if (weaponGraphics == null)
			weaponGraphics = [];
		
		// Load weapon graphic
		weaponGraphics[0] = FlxG.bitmap.add(weaponPath);
		
		// Load muzzle flash graphic
		muzzleFlashGraphic = FlxG.bitmap.add(smokePath);
		
		// Load bullet graphic
		bulletGraphic = FlxG.bitmap.add(bulletPath);
		
		// Load crosshair graphic
		crosshairGraphic = FlxG.bitmap.add(crosshairPath);
		
		// Load wall texture graphics
		brickTexture = FlxG.bitmap.add(brickPath);
		
		// Load sky and grass textures
		skyTexture = FlxG.bitmap.add(skyPath);
		grassTexture = FlxG.bitmap.add(grassPath);
		
	}
}

