package states;

import core.GameConfig;
import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.ui.FlxButton;
import flixel.util.FlxColor;

class ContactState extends FlxState {
    var backButton:FlxButton;
    
    override public function create():Void {
        super.create();
        
        // Set background color
        FlxG.camera.bgColor = FlxColor.fromRGB(20, 20, 30);
        
        // Make mouse visible
        FlxG.mouse.visible = true;
        FlxG.mouse.useSystemCursor = true;
        
        // Ensure menu music is playing
        try {
            if (FlxG.sound.music == null || !FlxG.sound.music.playing) {
                FlxG.sound.playMusic("assets/music/juanjo_sound - FPS Menu Music Themes v.1.01/juanjo - FPS Menu Music Theme 3.wav", 0.5, true);
            }
        } catch (e:Dynamic) {
            trace("Could not load menu music: " + e);
        }
        
        // Title
        var titleText = new FlxText(0, 60, GameConfig.SCREEN_W, "CONTACT US");
        titleText.setFormat(null, 36, FlxColor.WHITE, "center");
        titleText.setBorderStyle(OUTLINE, FlxColor.BLACK, 2);
        titleText.scrollFactor.set(0, 0);
        add(titleText);
        
        // Contact information
        var yPos = 160;
        var lineSpacing = 40;
        
        addContactLine("DEVELOPER INFORMATION", yPos, FlxColor.YELLOW, 24);
        yPos += lineSpacing + 20;
        
        addContactLine("Game: Hostage Escaper", yPos, FlxColor.WHITE, 18);
        yPos += lineSpacing;
        
        addContactLine("Genre: First Person Shooter", yPos, FlxColor.WHITE, 18);
        yPos += lineSpacing;
        
        addContactLine("Engine: HaxeFlixel", yPos, FlxColor.WHITE, 18);
        yPos += lineSpacing + 20;
        
        addContactLine("FOR SUPPORT & INQUIRIES:", yPos, FlxColor.CYAN, 20);
        yPos += lineSpacing;
        
        addContactLine("Email: support@hostageescaper.com", yPos, FlxColor.LIME, 16);
        yPos += lineSpacing;
        
        addContactLine("Website: www.hostageescaper.com", yPos, FlxColor.LIME, 16);
        yPos += lineSpacing;
        
        addContactLine("Discord: discord.gg/hostageescaper", yPos, FlxColor.LIME, 16);
        
        // Back button
        backButton = new FlxButton((GameConfig.SCREEN_W - 200) / 2, GameConfig.SCREEN_H - 80, "BACK TO MENU", onBackClick);
        backButton.setSize(200, 40);
        styleButton(backButton);
        add(backButton);
        
        // Footer
        var footer = new FlxText(0, GameConfig.SCREEN_H - 40, GameConfig.SCREEN_W, "© 2025 Hostage Escaper. All Rights Reserved.");
        footer.setFormat(null, 10, FlxColor.GRAY, "center");
        footer.scrollFactor.set(0, 0);
        add(footer);
    }
    
    function addContactLine(text:String, y:Float, color:FlxColor, size:Int):Void {
        var line = new FlxText(0, y, GameConfig.SCREEN_W, text);
        line.setFormat(null, size, color, "center");
        line.scrollFactor.set(0, 0);
        add(line);
    }
    
    function styleButton(button:FlxButton):Void {
        button.label.setFormat(null, 16, FlxColor.WHITE, "center");
        button.label.setBorderStyle(OUTLINE, FlxColor.BLACK, 1);
        
        var normalColor = FlxColor.fromRGB(50, 100, 200);
        var hoverColor = FlxColor.fromRGB(70, 140, 255);
        
        button.makeGraphic(Std.int(button.width), Std.int(button.height), normalColor);
        button.onOver.callback = function() {
            button.makeGraphic(Std.int(button.width), Std.int(button.height), hoverColor);
        };
        button.onOut.callback = function() {
            button.makeGraphic(Std.int(button.width), Std.int(button.height), normalColor);
        };
    }
    
    function onBackClick():Void {
        FlxG.switchState(MenuState.new);
    }
    
    override public function update(elapsed:Float):Void {
        super.update(elapsed);
        
        // ESC key to go back
        if (FlxG.keys.justPressed.ESCAPE) {
            onBackClick();
        }
    }
}

