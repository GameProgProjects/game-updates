package entities;

import flixel.FlxG;
import flixel.FlxSprite;

/**
 * Spritesheet Enemy compatible with legacy pulsing fields.
 * PNGs expected at: assets/images/Idle.png, Walk.png, Dead.png
 * Adjust FRAME_W / FRAME_H if your per-frame size differs.
 */
class Enemy extends FlxSprite
{
    // World position (set by your managers)
    public var worldX:Float;
    public var worldY:Float;

    // Legacy fields referenced by Raycaster/EnemyManager
    public var drift:Float = 0;            // used for pulse/wobble
    public var flash:Float = 0;            // flash intensity (0..1)
    public var fade:Float  = 1;            // fade intensity (0..1)
    public var visualOffsetX:Float = 0;    // wobble offsets
    public var visualOffsetY:Float = 0;

    public var deathAnimationComplete:Bool = false;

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

        // randomize drift a bit so pulse differs per enemy
        drift = (Std.random(200) / 100.0) - 1.0;

        // you position in screen space each frame
        scrollFactor.set(0, 0);

        // start alive & idling
        alive = true;
        loadSheet("idle");
        animation.play("idle");
    }

    // ------------------ SHEETS + ANIMS ------------------

    inline function defineAnims(sheet:String):Void
    {
        animation.destroyAnimations();
        switch (sheet)
        {
            case "idle":
                // Idle.png: 7 frames
                animation.add("idle", [0,1,2,3,4,5,6], 8, true);
            case "walk":
                // Walk.png: 10 frames
                animation.add("walk", [0,1,2,3,4,5,6,7,8,9], 10, true);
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
            case "walk":
                loadGraphic("assets/images/Walk.png", true, FRAME_W, FRAME_H);
            case "dead":
                loadGraphic("assets/images/Dead.png", true, FRAME_W, FRAME_H);
        }

        defineAnims(sheet);
        updateHitbox();
    }

    // ------------------ STATE CONTROL ------------------

    /** Managers call this to toggle walking vs idle animation. */
    public function updateAnimationState(moving:Bool):Void
    {
        if (!alive)
        {
            loadSheet("dead");
            if (animation.name != "dead") animation.play("dead", true);
            return;
        }

        if (moving)
        {
            loadSheet("walk");
            if (animation.name != "walk") animation.play("walk");
        }
        else
        {
            loadSheet("idle");
            if (animation.name != "idle") animation.play("idle");
        }
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        // when dead, note when the one-shot finishes
        if (!alive && !deathAnimationComplete && animation.finished)
            deathAnimationComplete = true;
    }

    public function updateWorldPosition(nx:Float, ny:Float):Void
    {
        worldX = nx;
        worldY = ny;
    }

    /** Legacy hit effect used by your managers/raycaster. */
    public function takeDamage():Void
    {
        if (!alive) return;
        alive = false;

        // external code already decays these; initialize to full
        flash = 1.0;
        fade  = 1.0;

        loadSheet("dead");
        animation.play("dead", true);
        deathAnimationComplete = false;
    }
}
