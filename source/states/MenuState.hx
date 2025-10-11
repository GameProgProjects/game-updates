package states;

import core.GameConfig;
import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.ui.FlxButton;
import flixel.util.FlxColor;

class MenuState extends FlxState {
    var titleText:FlxText;
    var playButton:FlxButton;
    var tutorialButton:FlxButton;
    var contactButton:FlxButton;
    var exitButton:FlxButton;
    
    override public function create():Void {
        super.create();
        
        // Set background color to a dark theme
        FlxG.camera.bgColor = FlxColor.fromRGB(20, 20, 30);
        
        // Make mouse visible for menu
        FlxG.mouse.visible = true;
        FlxG.mouse.useSystemCursor = true;
        
        // Game Title
        titleText = new FlxText(0, 80, GameConfig.SCREEN_W, "HOSTAGE ESCAPER");
        titleText.setFormat(null, 48, FlxColor.WHITE, "center");
        titleText.setBorderStyle(OUTLINE, FlxColor.BLACK, 3);
        titleText.scrollFactor.set(0, 0);
        add(titleText);
        
        // Subtitle
        var subtitle = new FlxText(0, 150, GameConfig.SCREEN_W, "A First Person Shooter Experience");
        subtitle.setFormat(null, 16, FlxColor.GRAY, "center");
        subtitle.scrollFactor.set(0, 0);
        add(subtitle);
        
        // Calculate button positions
        var buttonWidth = 200;
        var buttonHeight = 40;
        var buttonX = (GameConfig.SCREEN_W - buttonWidth) / 2;
        var startY = 220;
        var buttonSpacing = 60;
        
        // Play Button
        playButton = new FlxButton(buttonX, startY, "PLAY", onPlayClick);
        playButton.setSize(buttonWidth, buttonHeight);
        styleButton(playButton, FlxColor.fromRGB(50, 150, 50));
        add(playButton);
        
        // Tutorial Button
        tutorialButton = new FlxButton(buttonX, startY + buttonSpacing, "GAME TUTORIAL", onTutorialClick);
        tutorialButton.setSize(buttonWidth, buttonHeight);
        styleButton(tutorialButton, FlxColor.fromRGB(50, 100, 200));
        add(tutorialButton);
        
        // Contact Us Button
        contactButton = new FlxButton(buttonX, startY + buttonSpacing * 2, "CONTACT US", onContactClick);
        contactButton.setSize(buttonWidth, buttonHeight);
        styleButton(contactButton, FlxColor.fromRGB(200, 100, 50));
        add(contactButton);
        
        // Exit Button
        exitButton = new FlxButton(buttonX, startY + buttonSpacing * 3, "EXIT", onExitClick);
        exitButton.setSize(buttonWidth, buttonHeight);
        styleButton(exitButton, FlxColor.fromRGB(150, 50, 50));
        add(exitButton);
        
        // Controls info at bottom
        var controlsText = new FlxText(0, GameConfig.SCREEN_H - 60, GameConfig.SCREEN_W, 
            "Controls: WASD - Move | Shift - Sprint | Mouse - Look | Left Click - Shoot | R - Reload");
        controlsText.setFormat(null, 12, FlxColor.GRAY, "center");
        controlsText.scrollFactor.set(0, 0);
        add(controlsText);
        
        // Music should already be playing from SplashState
        // But ensure it's playing in case user came back from game
        try {
            if (FlxG.sound.music == null || !FlxG.sound.music.playing) {
                FlxG.sound.playMusic("assets/music/juanjo_sound - FPS Menu Music Themes v.1.01/juanjo - FPS Menu Music Theme 3.wav", 0.5, true);
            }
        } catch (e:Dynamic) {
            trace("Could not load menu music: " + e);
        }
    }
    
    function styleButton(button:FlxButton, color:FlxColor):Void {
        button.label.setFormat(null, 16, FlxColor.WHITE, "center");
        button.label.setBorderStyle(OUTLINE, FlxColor.BLACK, 1);
        
        // Create colored background for button
        var normalColor = color;
        var hoverColor = FlxColor.fromRGB(
            Std.int(Math.min(255, normalColor.red * 1.3)),
            Std.int(Math.min(255, normalColor.green * 1.3)),
            Std.int(Math.min(255, normalColor.blue * 1.3))
        );
        
        button.makeGraphic(Std.int(button.width), Std.int(button.height), normalColor);
        button.onOver.callback = function() {
            button.makeGraphic(Std.int(button.width), Std.int(button.height), hoverColor);
        };
        button.onOut.callback = function() {
            button.makeGraphic(Std.int(button.width), Std.int(button.height), normalColor);
        };
    }
    
    function onPlayClick():Void {
        // Transition to play state
        // (PlayState will handle stopping menu music and starting gameplay music)
        FlxG.switchState(PlayState.new);
    }
    
    function onTutorialClick():Void {
        // TODO: Implement image-based tutorial with spacebar navigation
        // This will show storyline and tutorial using images from assets
        trace("Tutorial - Coming Soon!");
        
        // Optional: Show a "Coming Soon" message
        var comingSoonText = new FlxText(0, GameConfig.SCREEN_H / 2 - 20, GameConfig.SCREEN_W, "TUTORIAL COMING SOON!");
        comingSoonText.setFormat(null, 24, FlxColor.YELLOW, "center");
        comingSoonText.setBorderStyle(OUTLINE, FlxColor.BLACK, 2);
        comingSoonText.scrollFactor.set(0, 0);
        add(comingSoonText);
        
        // Remove the message after 2 seconds
        haxe.Timer.delay(function() {
            if (comingSoonText != null) {
                remove(comingSoonText);
            }
        }, 2000);
    }
    
    function onContactClick():Void {
        // Switch to contact state
        FlxG.switchState(ContactState.new);
    }
    
    function onExitClick():Void {
        // Exit the game
        #if (web || html5)
        // On web, show a message or return to menu
        trace("Cannot exit in web browser");
        #else
        // On desktop, actually exit
        Sys.exit(0);
        #end
    }
    
    override public function update(elapsed:Float):Void {
        super.update(elapsed);
        
        // Optional: Add ESC key to exit
        if (FlxG.keys.justPressed.ESCAPE) {
            onExitClick();
        }
    }
}

