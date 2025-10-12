package;

import haxe.io.Bytes;
import haxe.io.Path;
import lime.utils.AssetBundle;
import lime.utils.AssetLibrary;
import lime.utils.AssetManifest;
import lime.utils.Assets;

#if sys
import sys.FileSystem;
#end

#if disable_preloader_assets
@:dox(hide) class ManifestResources {
	public static var preloadLibraries:Array<Dynamic>;
	public static var preloadLibraryNames:Array<String>;
	public static var rootPath:String;

	public static function init (config:Dynamic):Void {
		preloadLibraries = new Array ();
		preloadLibraryNames = new Array ();
	}
}
#else
@:access(lime.utils.Assets)


@:keep @:dox(hide) class ManifestResources {


	public static var preloadLibraries:Array<AssetLibrary>;
	public static var preloadLibraryNames:Array<String>;
	public static var rootPath:String;


	public static function init (config:Dynamic):Void {

		preloadLibraries = new Array ();
		preloadLibraryNames = new Array ();

		rootPath = null;

		if (config != null && Reflect.hasField (config, "rootPath")) {

			rootPath = Reflect.field (config, "rootPath");

			if(!StringTools.endsWith (rootPath, "/")) {

				rootPath += "/";

			}

		}

		if (rootPath == null) {

			#if (ios || tvos || webassembly)
			rootPath = "assets/";
			#elseif android
			rootPath = "";
			#elseif (console || sys)
			rootPath = lime.system.System.applicationDirectory;
			#else
			rootPath = "./";
			#end

		}

		#if (openfl && !flash && !display)
		openfl.text.Font.registerFont (__ASSET__OPENFL__flixel_fonts_nokiafc22_ttf);
		openfl.text.Font.registerFont (__ASSET__OPENFL__flixel_fonts_monsterrat_ttf);
		
		#end

		var data, manifest, library, bundle;

		data = '{"name":null,"assets":"aoy4:pathy34:assets%2Fdata%2Fdata-goes-here.txty4:sizezy4:typey4:TEXTy2:idR1y7:preloadtgoR0y31:assets%2Fimages%2Fblaster-a.pngR2i1771R3y5:IMAGER5R7R6tgoR0y28:assets%2Fimages%2FBRICKS.pngR2i401R3R8R5R9R6tgoR0y33:assets%2Fimages%2Fbullet-foam.pngR2i731R3R8R5R10R6tgoR0y34:assets%2Fimages%2Fcrosshair006.pngR2i165R3R8R5R11R6tgoR0y26:assets%2Fimages%2FDead.pngR2i21811R3R8R5R12R6tgoR0y27:assets%2Fimages%2Fgrass.jpgR2i84900R3R8R5R13R6tgoR0y27:assets%2Fimages%2Fgrass.pngR2i192833R3R8R5R14R6tgoR0y26:assets%2Fimages%2FIdle.pngR2i21071R3R8R5R15R6tgoR0y36:assets%2Fimages%2Fimages-go-here.txtR2zR3R4R5R16R6tgoR0y26:assets%2Fimages%2FShot.pngR2i25248R3R8R5R17R6tgoR0y25:assets%2Fimages%2Fsky.jpgR2i181440R3R8R5R18R6tgoR0y27:assets%2Fimages%2Fsmoke.pngR2i2082R3R8R5R19R6tgoR0y38:assets%2Fimages%2FStory%20line%2F1.pngR2i750020R3R8R5R20R6tgoR0y38:assets%2Fimages%2FStory%20line%2F2.pngR2i178245R3R8R5R21R6tgoR0y38:assets%2Fimages%2FStory%20line%2F3.pngR2i175588R3R8R5R22R6tgoR0y38:assets%2Fimages%2FStory%20line%2F4.pngR2i185735R3R8R5R23R6tgoR0y38:assets%2Fimages%2FStory%20line%2F5.pngR2i753768R3R8R5R24R6tgoR0y38:assets%2Fimages%2FStory%20line%2F6.pngR2i732879R3R8R5R25R6tgoR0y38:assets%2Fimages%2FStory%20line%2F7.pngR2i871593R3R8R5R26R6tgoR2i3126218R3y5:MUSICR5y24:assets%2Fmusic%2Fbgm.mp3y9:pathGroupaR28hR6tgoR2i5418795R3R27R5y50:assets%2Fmusic%2FCry%20For%20Me%20The%20Weeknd.mp3R29aR30hR6tgoR2i62528468R3y5:SOUNDR5y122:assets%2Fmusic%2Fjuanjo_sound%20-%20FPS%20Menu%20Music%20Themes%20v.1.01%2Fjuanjo%20-%20FPS%20Menu%20Music%20Theme%203.wavR29aR32hR6tgoR0y36:assets%2Fmusic%2Fmusic-goes-here.txtR2zR3R4R5R33R6tgoR2i30825R3R27R5y26:assets%2Fsounds%2Fcong.mp3R29aR34hR6tgoR2i7837R3R27R5y33:assets%2Fsounds%2Fempty_click.mp3R29aR35hR6tgoR2i67584R3R27R5y31:assets%2Fsounds%2Fgame_over.mp3R29aR36hR6tgoR2i50688R3R27R5y34:assets%2Fsounds%2Fgrunt1-68324.mp3R29aR37hR6tgoR2i94560R3R27R5y36:assets%2Fsounds%2Fgun-shot-close.mp3R29aR38hR6tgoR2i79411R3R27R5y32:assets%2Fsounds%2Flmg_fire01.mp3R29aR39hR6tgoR2i35328R3R27R5y26:assets%2Fsounds%2Fouch.mp3R29aR40hR6tgoR2i769044R3R27R5y25:assets%2Fsounds%2Fsad.mp3R29aR41hR6tgoR0y36:assets%2Fsounds%2Fsounds-go-here.txtR2zR3R4R5R42R6tgoR2i70080R3R27R5y29:assets%2Fsounds%2Fyou_won.mp3R29aR43hR6tgoR2i8220R3R27R5y26:flixel%2Fsounds%2Fbeep.mp3R29aR44y26:flixel%2Fsounds%2Fbeep.ogghR6tgoR2i39706R3R27R5y28:flixel%2Fsounds%2Fflixel.mp3R29aR46y28:flixel%2Fsounds%2Fflixel.ogghR6tgoR2i6840R3R31R5R45R29aR44R45hgoR2i33629R3R31R5R47R29aR46R47hgoR2i15744R3y4:FONTy9:classNamey35:__ASSET__flixel_fonts_nokiafc22_ttfR5y30:flixel%2Ffonts%2Fnokiafc22.ttfR6tgoR2i29724R3R48R49y36:__ASSET__flixel_fonts_monsterrat_ttfR5y31:flixel%2Ffonts%2Fmonsterrat.ttfR6tgoR0y33:flixel%2Fimages%2Fui%2Fbutton.pngR2i222R3R8R5R54R6tgoR0y36:flixel%2Fimages%2Flogo%2Fdefault.pngR2i484R3R8R5R55R6tgh","rootPath":null,"version":2,"libraryArgs":[],"libraryType":null}';
		manifest = AssetManifest.parse (data, rootPath);
		library = AssetLibrary.fromManifest (manifest);
		Assets.registerLibrary ("default", library);
		

		library = Assets.getLibrary ("default");
		if (library != null) preloadLibraries.push (library);
		else preloadLibraryNames.push ("default");
		

	}


}

#if !display
#if flash

@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_data_data_goes_here_txt extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_blaster_a_png extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_bricks_png extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_bullet_foam_png extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_crosshair006_png extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_dead_png extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_grass_jpg extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_grass_png extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_idle_png extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_images_go_here_txt extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_shot_png extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_sky_jpg extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_smoke_png extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_story_line_1_png extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_story_line_2_png extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_story_line_3_png extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_story_line_4_png extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_story_line_5_png extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_story_line_6_png extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_story_line_7_png extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_music_bgm_mp3 extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_music_cry_for_me_the_weeknd_mp3 extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_music_juanjo_sound___fps_menu_music_themes_v_1_01_juanjo___fps_menu_music_theme_3_wav extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_music_music_goes_here_txt extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_sounds_cong_mp3 extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_sounds_empty_click_mp3 extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_sounds_game_over_mp3 extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_sounds_grunt1_68324_mp3 extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_sounds_gun_shot_close_mp3 extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_sounds_lmg_fire01_mp3 extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_sounds_ouch_mp3 extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_sounds_sad_mp3 extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_sounds_sounds_go_here_txt extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_sounds_you_won_mp3 extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__flixel_sounds_beep_mp3 extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__flixel_sounds_flixel_mp3 extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__flixel_sounds_beep_ogg extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__flixel_sounds_flixel_ogg extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__flixel_fonts_nokiafc22_ttf extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__flixel_fonts_monsterrat_ttf extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__flixel_images_ui_button_png extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__flixel_images_logo_default_png extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__manifest_default_json extends null { }


#elseif (desktop || cpp)

@:keep @:file("assets/data/data-goes-here.txt") @:noCompletion #if display private #end class __ASSET__assets_data_data_goes_here_txt extends haxe.io.Bytes {}
@:keep @:image("assets/images/blaster-a.png") @:noCompletion #if display private #end class __ASSET__assets_images_blaster_a_png extends lime.graphics.Image {}
@:keep @:image("assets/images/BRICKS.png") @:noCompletion #if display private #end class __ASSET__assets_images_bricks_png extends lime.graphics.Image {}
@:keep @:image("assets/images/bullet-foam.png") @:noCompletion #if display private #end class __ASSET__assets_images_bullet_foam_png extends lime.graphics.Image {}
@:keep @:image("assets/images/crosshair006.png") @:noCompletion #if display private #end class __ASSET__assets_images_crosshair006_png extends lime.graphics.Image {}
@:keep @:image("assets/images/Dead.png") @:noCompletion #if display private #end class __ASSET__assets_images_dead_png extends lime.graphics.Image {}
@:keep @:image("assets/images/grass.jpg") @:noCompletion #if display private #end class __ASSET__assets_images_grass_jpg extends lime.graphics.Image {}
@:keep @:image("assets/images/grass.png") @:noCompletion #if display private #end class __ASSET__assets_images_grass_png extends lime.graphics.Image {}
@:keep @:image("assets/images/Idle.png") @:noCompletion #if display private #end class __ASSET__assets_images_idle_png extends lime.graphics.Image {}
@:keep @:file("assets/images/images-go-here.txt") @:noCompletion #if display private #end class __ASSET__assets_images_images_go_here_txt extends haxe.io.Bytes {}
@:keep @:image("assets/images/Shot.png") @:noCompletion #if display private #end class __ASSET__assets_images_shot_png extends lime.graphics.Image {}
@:keep @:image("assets/images/sky.jpg") @:noCompletion #if display private #end class __ASSET__assets_images_sky_jpg extends lime.graphics.Image {}
@:keep @:image("assets/images/smoke.png") @:noCompletion #if display private #end class __ASSET__assets_images_smoke_png extends lime.graphics.Image {}
@:keep @:image("assets/images/Story line/1.png") @:noCompletion #if display private #end class __ASSET__assets_images_story_line_1_png extends lime.graphics.Image {}
@:keep @:image("assets/images/Story line/2.png") @:noCompletion #if display private #end class __ASSET__assets_images_story_line_2_png extends lime.graphics.Image {}
@:keep @:image("assets/images/Story line/3.png") @:noCompletion #if display private #end class __ASSET__assets_images_story_line_3_png extends lime.graphics.Image {}
@:keep @:image("assets/images/Story line/4.png") @:noCompletion #if display private #end class __ASSET__assets_images_story_line_4_png extends lime.graphics.Image {}
@:keep @:image("assets/images/Story line/5.png") @:noCompletion #if display private #end class __ASSET__assets_images_story_line_5_png extends lime.graphics.Image {}
@:keep @:image("assets/images/Story line/6.png") @:noCompletion #if display private #end class __ASSET__assets_images_story_line_6_png extends lime.graphics.Image {}
@:keep @:image("assets/images/Story line/7.png") @:noCompletion #if display private #end class __ASSET__assets_images_story_line_7_png extends lime.graphics.Image {}
@:keep @:file("assets/music/bgm.mp3") @:noCompletion #if display private #end class __ASSET__assets_music_bgm_mp3 extends haxe.io.Bytes {}
@:keep @:file("assets/music/Cry For Me The Weeknd.mp3") @:noCompletion #if display private #end class __ASSET__assets_music_cry_for_me_the_weeknd_mp3 extends haxe.io.Bytes {}
@:keep @:file("assets/music/juanjo_sound - FPS Menu Music Themes v.1.01/juanjo - FPS Menu Music Theme 3.wav") @:noCompletion #if display private #end class __ASSET__assets_music_juanjo_sound___fps_menu_music_themes_v_1_01_juanjo___fps_menu_music_theme_3_wav extends haxe.io.Bytes {}
@:keep @:file("assets/music/music-goes-here.txt") @:noCompletion #if display private #end class __ASSET__assets_music_music_goes_here_txt extends haxe.io.Bytes {}
@:keep @:file("assets/sounds/cong.mp3") @:noCompletion #if display private #end class __ASSET__assets_sounds_cong_mp3 extends haxe.io.Bytes {}
@:keep @:file("assets/sounds/empty_click.mp3") @:noCompletion #if display private #end class __ASSET__assets_sounds_empty_click_mp3 extends haxe.io.Bytes {}
@:keep @:file("assets/sounds/game_over.mp3") @:noCompletion #if display private #end class __ASSET__assets_sounds_game_over_mp3 extends haxe.io.Bytes {}
@:keep @:file("assets/sounds/grunt1-68324.mp3") @:noCompletion #if display private #end class __ASSET__assets_sounds_grunt1_68324_mp3 extends haxe.io.Bytes {}
@:keep @:file("assets/sounds/gun-shot-close.mp3") @:noCompletion #if display private #end class __ASSET__assets_sounds_gun_shot_close_mp3 extends haxe.io.Bytes {}
@:keep @:file("assets/sounds/lmg_fire01.mp3") @:noCompletion #if display private #end class __ASSET__assets_sounds_lmg_fire01_mp3 extends haxe.io.Bytes {}
@:keep @:file("assets/sounds/ouch.mp3") @:noCompletion #if display private #end class __ASSET__assets_sounds_ouch_mp3 extends haxe.io.Bytes {}
@:keep @:file("assets/sounds/sad.mp3") @:noCompletion #if display private #end class __ASSET__assets_sounds_sad_mp3 extends haxe.io.Bytes {}
@:keep @:file("assets/sounds/sounds-go-here.txt") @:noCompletion #if display private #end class __ASSET__assets_sounds_sounds_go_here_txt extends haxe.io.Bytes {}
@:keep @:file("assets/sounds/you_won.mp3") @:noCompletion #if display private #end class __ASSET__assets_sounds_you_won_mp3 extends haxe.io.Bytes {}
@:keep @:file("C:/HaxeToolkit/haxe/lib/flixel/6,1,0/assets/sounds/beep.mp3") @:noCompletion #if display private #end class __ASSET__flixel_sounds_beep_mp3 extends haxe.io.Bytes {}
@:keep @:file("C:/HaxeToolkit/haxe/lib/flixel/6,1,0/assets/sounds/flixel.mp3") @:noCompletion #if display private #end class __ASSET__flixel_sounds_flixel_mp3 extends haxe.io.Bytes {}
@:keep @:file("C:/HaxeToolkit/haxe/lib/flixel/6,1,0/assets/sounds/beep.ogg") @:noCompletion #if display private #end class __ASSET__flixel_sounds_beep_ogg extends haxe.io.Bytes {}
@:keep @:file("C:/HaxeToolkit/haxe/lib/flixel/6,1,0/assets/sounds/flixel.ogg") @:noCompletion #if display private #end class __ASSET__flixel_sounds_flixel_ogg extends haxe.io.Bytes {}
@:keep @:font("export/html5/obj/webfont/nokiafc22.ttf") @:noCompletion #if display private #end class __ASSET__flixel_fonts_nokiafc22_ttf extends lime.text.Font {}
@:keep @:font("export/html5/obj/webfont/monsterrat.ttf") @:noCompletion #if display private #end class __ASSET__flixel_fonts_monsterrat_ttf extends lime.text.Font {}
@:keep @:image("C:/HaxeToolkit/haxe/lib/flixel/6,1,0/assets/images/ui/button.png") @:noCompletion #if display private #end class __ASSET__flixel_images_ui_button_png extends lime.graphics.Image {}
@:keep @:image("C:/HaxeToolkit/haxe/lib/flixel/6,1,0/assets/images/logo/default.png") @:noCompletion #if display private #end class __ASSET__flixel_images_logo_default_png extends lime.graphics.Image {}
@:keep @:file("") @:noCompletion #if display private #end class __ASSET__manifest_default_json extends haxe.io.Bytes {}



#else

@:keep @:expose('__ASSET__flixel_fonts_nokiafc22_ttf') @:noCompletion #if display private #end class __ASSET__flixel_fonts_nokiafc22_ttf extends lime.text.Font { public function new () { #if !html5 __fontPath = "flixel/fonts/nokiafc22"; #else ascender = 2048; descender = -512; height = 2816; numGlyphs = 172; underlinePosition = -640; underlineThickness = 256; unitsPerEM = 2048; #end name = "Nokia Cellphone FC Small"; super (); }}
@:keep @:expose('__ASSET__flixel_fonts_monsterrat_ttf') @:noCompletion #if display private #end class __ASSET__flixel_fonts_monsterrat_ttf extends lime.text.Font { public function new () { #if !html5 __fontPath = "flixel/fonts/monsterrat"; #else ascender = 968; descender = -251; height = 1219; numGlyphs = 263; underlinePosition = -150; underlineThickness = 50; unitsPerEM = 1000; #end name = "Monsterrat"; super (); }}


#end

#if (openfl && !flash)

#if html5
@:keep @:expose('__ASSET__OPENFL__flixel_fonts_nokiafc22_ttf') @:noCompletion #if display private #end class __ASSET__OPENFL__flixel_fonts_nokiafc22_ttf extends openfl.text.Font { public function new () { __fromLimeFont (new __ASSET__flixel_fonts_nokiafc22_ttf ()); super (); }}
@:keep @:expose('__ASSET__OPENFL__flixel_fonts_monsterrat_ttf') @:noCompletion #if display private #end class __ASSET__OPENFL__flixel_fonts_monsterrat_ttf extends openfl.text.Font { public function new () { __fromLimeFont (new __ASSET__flixel_fonts_monsterrat_ttf ()); super (); }}

#else
@:keep @:expose('__ASSET__OPENFL__flixel_fonts_nokiafc22_ttf') @:noCompletion #if display private #end class __ASSET__OPENFL__flixel_fonts_nokiafc22_ttf extends openfl.text.Font { public function new () { __fromLimeFont (new __ASSET__flixel_fonts_nokiafc22_ttf ()); super (); }}
@:keep @:expose('__ASSET__OPENFL__flixel_fonts_monsterrat_ttf') @:noCompletion #if display private #end class __ASSET__OPENFL__flixel_fonts_monsterrat_ttf extends openfl.text.Font { public function new () { __fromLimeFont (new __ASSET__flixel_fonts_monsterrat_ttf ()); super (); }}

#end

#end
#end

#end