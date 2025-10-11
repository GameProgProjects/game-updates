package states;

import core.GameConfig;
import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;

class SplashState extends FlxState {
    var titleText:FlxText;
    var promptText:FlxText;
    var canStart:Bool = true;
    
    override public function create():Void {
        super.create();
        
        // Set background color to dark theme
        FlxG.camera.bgColor = FlxColor.fromRGB(10, 10, 20);
        
        // Make mouse visible
        FlxG.mouse.visible = true;
        FlxG.mouse.useSystemCursor = true;
        
        // Game Title - Large and centered
        titleText = new FlxText(0, GameConfig.SCREEN_H / 2 - 100, GameConfig.SCREEN_W, "HOSTAGE ESCAPER");
        titleText.setFormat(null, 56, FlxColor.WHITE, "center");
        titleText.setBorderStyle(OUTLINE, FlxColor.fromRGB(200, 50, 50), 4);
        titleText.scrollFactor.set(0, 0);
        add(titleText);
        
        // Subtitle
        var subtitle = new FlxText(0, GameConfig.SCREEN_H / 2 - 30, GameConfig.SCREEN_W, "A First Person Shooter Experience");
        subtitle.setFormat(null, 18, FlxColor.GRAY, "center");
        subtitle.scrollFactor.set(0, 0);
        add(subtitle);
        
        // Prompt text - will blink
        promptText = new FlxText(0, GameConfig.SCREEN_H / 2 + 60, GameConfig.SCREEN_W, "CLICK ANYWHERE TO START");
        promptText.setFormat(null, 20, FlxColor.LIME, "center");
        promptText.setBorderStyle(OUTLINE, FlxColor.BLACK, 2);
        promptText.scrollFactor.set(0, 0);
        add(promptText);
        
        // Version/Copyright at bottom
        var footer = new FlxText(0, GameConfig.SCREEN_H - 30, GameConfig.SCREEN_W, "© 2025 Hostage Escaper");
        footer.setFormat(null, 10, FlxColor.GRAY, "center");
        footer.scrollFactor.set(0, 0);
        add(footer);
    }
    
    override public function update(elapsed:Float):Void {
        super.update(elapsed);
        
        // Check for mouse click or any key press
        if (canStart && (FlxG.mouse.justPressed || FlxG.keys.justPressed.ANY)) {
            canStart = false;
            startGame();
        }
    }
    
    function startGame():Void {
        // Start the menu music
        try {
            FlxG.sound.playMusic("assets/music/juanjo_sound - FPS Menu Music Themes v.1.01/juanjo - FPS Menu Music Theme 3.wav", 0.5, true);
        } catch (e:Dynamic) {
            trace("Could not load menu music: " + e);
        }
        
        // Transition to menu state
        FlxG.switchState(MenuState.new);
    }
}

