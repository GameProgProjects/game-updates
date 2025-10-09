package;

import flixel.FlxGame;
import openfl.display.Sprite;
import core.GameConfig;
import states.PlayState;

class Main extends Sprite {
    public function new() {
        super();
        addChild(new FlxGame(GameConfig.SCREEN_W, GameConfig.SCREEN_H, PlayState));
    }
}
