package entities;

import flixel.FlxG;
import flixel.FlxSprite;

/**
 * Spritesheet Enemy compatible with legacy pulsing fields.
 * PNGs expected at: assets/images/Idle.png, Dead.png
 * Adjust FRAME_W / FRAME_H if your per-frame size differs.
 */
class Enemy extends FlxSprite
{
    // World position (set by your managers)
    public var worldX:Float;
    public var worldY:Float;

	// Legacy fields referenced by Raycaster/EnemyManager
    public var flash:Float = 0;            // flash intensity (0..1)
	public var fade:Float = 1; // fade intensity (0..1)

	// Attack state
	public var isAttacking:Bool = false;
	public var attackCooldown:Float = 0;
    public var deathAnimationComplete:Bool = false;
	public var hasDealtDamageThisAttack:Bool = false;
	private var hasPlayedShotSound:Bool = false; // Track if gun shot sound played this attack

    // Alias property so old code using isAlive still works (maps to FlxBasic.alive)
    public var isAlive(get, set):Bool;
    inline function get_isAlive():Bool return alive;
    inline function set_isAlive(v:Bool):Bool { alive = v; return v; }

    static inline var FRAME_W:Int = 128;
    static inline var FRAME_H:Int = 128;

    var currentSheet:String = "";

    public function new(wx:Float, wy:Float)
    {
        super();
        worldX = wx;
        worldY = wy;

        // you position in screen space each frame
        scrollFactor.set(0, 0);

        // start alive & idling
        alive = true;
        loadSheet("idle");
        animation.play("idle");
        
        // Center the origin so both Idle and Dead animations position from the same point
        origin.set(FRAME_W / 2, FRAME_H / 2);
    }

    // ------------------ SHEETS + ANIMS ------------------

    inline function defineAnims(sheet:String):Void
    {
        animation.destroyAnimations();
        switch (sheet)
        {
            case "idle":
                // Idle.png: 7 frames
				animation.add("idle", [0, 1, 2, 3, 4, 5, 6], 8, true);
			case "shot":
				// Shot.png: 12 frames (complete pistol draw and fire animation)
				animation.add("shot", [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11], 12, false);
				trace("Defining shot animation with 12 frames at 12 FPS");
            case "dead":
                // Dead.png: 5 frames (one-shot)
                animation.add("dead", [0,1,2,3,4], 8, false);
        }
    }

    public function loadSheet(sheet:String):Void
    {
        if (currentSheet == sheet) return;
        currentSheet = sheet;

        switch (sheet)
        {
            case "idle":
				loadGraphic("assets/images/Idle.png", true, FRAME_W, FRAME_H);
			case "shot":
				loadGraphic("assets/images/Shot.png", true, FRAME_W, FRAME_H);
				trace("Loading Shot.png with 12 frames");
            case "dead":
                loadGraphic("assets/images/Dead.png", true, FRAME_W, FRAME_H);
        }

        defineAnims(sheet);
        updateHitbox();
        
        // Re-center origin after loading new sheet to ensure consistent positioning
        origin.set(FRAME_W, FRAME_H);
    }

    // ------------------ STATE CONTROL ------------------

	/** Managers call this to set animation state. */
    public function updateAnimationState(moving:Bool):Void
    {
        if (!alive)
        {
            loadSheet("dead");
            if (animation.name != "dead") animation.play("dead", true);
            return;
        }

		// If attacking, play shot animation
		if (isAttacking)
		{
			loadSheet("shot");
			if (animation.name != "shot")
				animation.play("shot", true);
			return;
		}

		// Enemies are stationary, idle when not attacking
		loadSheet("idle");
		if (animation.name != "idle")
			animation.play("idle");
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

		// Handle attack cooldown
		if (attackCooldown > 0)
			attackCooldown -= elapsed;

		// Play gun shot sound at 8th frame (index 7) of shot animation
		if (isAttacking && animation.name == "shot" && animation.frameIndex == 7 && !hasPlayedShotSound)
		{
			// Play gun shot sound once at frame 7 (8th frame)
			FlxG.sound.play("assets/sounds/gun-shot-close.mp3", 0.5); // 50% volume
			hasPlayedShotSound = true; // Prevent sound from playing multiple times
		}

		// When shot animation finishes, return to idle
		if (isAttacking && animation.finished)
		{
			isAttacking = false;
			// hasDealtDamageThisAttack remains true so EnemyManager can apply damage
		}

        // when dead, note when the one-shot finishes
        if (!alive && !deathAnimationComplete && animation.finished)
            deathAnimationComplete = true;
    }
	/** Start attack animation - called by manager when in range */
	public function startAttack():Void
	{
		if (!alive || isAttacking || attackCooldown > 0)
			return;

		isAttacking = true;
		hasDealtDamageThisAttack = true; // Mark that damage should be dealt when animation finishes
		hasPlayedShotSound = false; // Reset sound flag for new attack
		attackCooldown = 4.0; // 4 second cooldown between attacks
	}


    /** Legacy hit effect used by your managers/raycaster. */
    public function takeDamage():Void
    {
        if (!alive) return;

        alive = false;

        // external code already decays these; initialize to full
        flash = 1.0;
        fade  = 1.0;

		// Cancel any ongoing attack - enemy dies immediately
		isAttacking = false;
		hasDealtDamageThisAttack = false; // Cancel damage since enemy died before finishing attack
        
        loadSheet("dead");
        animation.play("dead", true);
        deathAnimationComplete = false;
    }
}
