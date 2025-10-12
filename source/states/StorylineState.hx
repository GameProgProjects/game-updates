package states;

import core.GameConfig;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;

class StorylineState extends FlxState {
    var currentImageIndex:Int = 0;
    var totalImages:Int = 5;
    var currentSprite:FlxSprite;
    var promptText:FlxText;
    var canAdvance:Bool = true;
    var fadeTween:FlxTween;
    
    // Image paths
    var imagePaths:Array<String> = [
        "assets/images/Story line/1.png",
        "assets/images/Story line/2.png",
        "assets/images/Story line/3.png",
        "assets/images/Story line/4.png",
        "assets/images/Story line/5.png"
    ];
    
    override public function create():Void {
        super.create();
        
        // Set background color to black
        FlxG.camera.bgColor = FlxColor.BLACK;
        
        // Make mouse visible
        FlxG.mouse.visible = true;
        FlxG.mouse.useSystemCursor = true;
        
        // Play storyline music
        FlxG.sound.playMusic("assets/music/Cry For Me The Weeknd.mp3", 0.8, true);
        
        // Create prompt text at the very bottom
        promptText = new FlxText(0, GameConfig.SCREEN_H - 80, GameConfig.SCREEN_W, "Press SPACE to continue...");
        promptText.setFormat(null, 24, FlxColor.YELLOW, "center");
        promptText.setBorderStyle(OUTLINE, FlxColor.BLACK, 3);
        promptText.scrollFactor.set(0, 0);
        add(promptText);
        
        // Load first image
        loadCurrentImage();
    }
    
    override public function update(elapsed:Float):Void {
        super.update(elapsed);
        
        // Check for space bar press
        if (canAdvance && FlxG.keys.justPressed.SPACE) {
            advanceToNext();
        }
    }
    
    function loadCurrentImage():Void {
        // Remove previous image if it exists
        if (currentSprite != null) {
            remove(currentSprite);
            currentSprite.destroy();
        }
        
        // Create new sprite for current image
        currentSprite = new FlxSprite();
        currentSprite.loadGraphic(imagePaths[currentImageIndex]);
        currentSprite.scrollFactor.set(0, 0);
        
        // Scale image to fit screen while maintaining aspect ratio
        var scaleX = GameConfig.SCREEN_W / currentSprite.width;
        var scaleY = GameConfig.SCREEN_H / currentSprite.height;
        var scale = Math.min(scaleX, scaleY); // Use smaller scale to fit entirely on screen
        
        currentSprite.scale.set(scale, scale);
        currentSprite.updateHitbox();
        
        // Center the image on screen
        currentSprite.x = (GameConfig.SCREEN_W - currentSprite.width) / 2;
        currentSprite.y = (GameConfig.SCREEN_H - currentSprite.height) / 2;
        
        // Start with image faded in
        currentSprite.alpha = 1.0;
        add(currentSprite);
        
        // Bring prompt text to front by using members.remove and members.push
        // This ensures it's added at the end of the display list (top layer)
        members.remove(promptText);
        members.push(promptText);
        
        // Show prompt after a short delay
        promptText.alpha = 0;
        FlxTween.tween(promptText, {alpha: 1}, 0.5, {
            startDelay: 1.0,
            ease: FlxEase.quadInOut
        });
    }
    
    function advanceToNext():Void {
        canAdvance = false;
        
        // Fade out current image
        FlxTween.tween(currentSprite, {alpha: 0}, 0.5, {
            ease: FlxEase.quadInOut,
            onComplete: function(_) {
                currentImageIndex++;
                
                if (currentImageIndex < totalImages) {
                    // Load next image
                    loadCurrentImage();
                    canAdvance = true;
                } else {
                    // All images shown, transition to splash state
                    transitionToSplash();
                }
            }
        });
        
        // Fade out prompt
        FlxTween.tween(promptText, {alpha: 0}, 0.3);
    }
    
    function transitionToSplash():Void {
        // Stop storyline music before transitioning
        if (FlxG.sound.music != null) {
            FlxG.sound.music.stop();
        }
        
        // Fade to black
        FlxTween.tween(FlxG.camera, {alpha: 0}, 1.0, {
            ease: FlxEase.quadInOut,
            onComplete: function(_) {
                // Switch to splash state
                FlxG.switchState(SplashState.new);
            }
        });
    }
}
