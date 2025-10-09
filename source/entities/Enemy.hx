package entities;

class Enemy {
    public var x:Float;
    public var y:Float;
    public var alive:Bool = true;
    public var drift:Float = 0;
    public var flash:Float = 0;
    public var fade:Float = 1;

    // visual-only offsets for smooth movement illusion
    public var visualOffsetX:Float = 0;
    public var visualOffsetY:Float = 0;

    public function new(x:Float, y:Float) {
        this.x = x;
        this.y = y;
        drift = (Std.random(200) / 100.0) - 1.0;
    }
}

