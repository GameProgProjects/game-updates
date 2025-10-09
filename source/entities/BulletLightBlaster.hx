package entities;

import Assets;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;

class BulletLightBlaster extends FlxSprite
{
	public var damage:Int;
	public var speed:Float = 700; // Light Blaster bullet speed
	
	public function new(x:Float, y:Float, spreadAngle:Float = 0, bulletDamage:Int = 25)
	{
		super(x, y);
		
		damage = bulletDamage;
		
		// Load bullet graphic
		loadGraphic(Assets.bulletGraphic); // bullet-foam.png
		scale.set(1.0, 1.0);
		updateHitbox();
		
		// Center the bullet on the crosshair
		x -= width / 2;
		y -= height / 2;
		
		// Calculate velocity with spread
		var angleRad = (spreadAngle + 270) * Math.PI / 180; // 270 = up direction
		velocity.x = Math.cos(angleRad) * speed;
		velocity.y = Math.sin(angleRad) * speed;
		
		// Add rotation for visual effect
		angularVelocity = 360; // Spin the bullet
	}
	
	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		
		// Remove bullet when it goes off screen
		if (y < -height || y > FlxG.height + height || x < -width || x > FlxG.width + width)
		{
			kill();
		}
	}
	
	public function hit():Void
	{
		// Create a small explosion effect
		createHitEffect();
		kill();
	}
	
	private function createHitEffect():Void
	{
		// Simple red flash hit effect
		var effect = new FlxSprite(x - 5, y - 5);
		effect.makeGraphic(14, 14, FlxColor.RED);
		FlxG.state.add(effect);
		
		// Fade out the hit effect
		FlxTween.tween(effect, {alpha: 0}, 0.2, {
			onComplete: function(_) {
				effect.kill();
			}
		});
	}
}

