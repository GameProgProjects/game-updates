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

		data = '{"name":null,"assets":"aoy4:pathy34:assets%2Fdata%2Fdata-goes-here.txty4:sizezy4:typey4:TEXTy2:idR1y7:preloadtgoR0y31:assets%2Fimages%2Fblaster-a.pngR2i1771R3y5:IMAGER5R7R6tgoR0y28:assets%2Fimages%2FBRICKS.pngR2i401R3R8R5R9R6tgoR0y33:assets%2Fimages%2Fbullet-foam.pngR2i731R3R8R5R10R6tgoR0y34:assets%2Fimages%2Fcrosshair006.pngR2i165R3R8R5R11R6tgoR0y26:assets%2Fimages%2FDead.pngR2i21811R3R8R5R12R6tgoR0y27:assets%2Fimages%2Fgrass.pngR2i192833R3R8R5R13R6tgoR0y26:assets%2Fimages%2FIdle.pngR2i21071R3R8R5R14R6tgoR0y36:assets%2Fimages%2Fimages-go-here.txtR2zR3R4R5R15R6tgoR0y26:assets%2Fimages%2FShot.pngR2i25248R3R8R5R16R6tgoR0y26:assets%2Fimages%2Fsky1.pngR2i1079607R3R8R5R17R6tgoR0y27:assets%2Fimages%2Fsmoke.pngR2i2082R3R8R5R18R6tgoR2i3126218R3y5:MUSICR5y24:assets%2Fmusic%2Fbgm.mp3y9:pathGroupaR20hR6tgoR2i4028290R3R19R5y54:assets%2Fmusic%2Fblack-box-sudden-attack-edm-15551.mp3R21aR22hR6tgoR2i3679488R3R19R5y37:assets%2Fmusic%2Ffps-power-217792.mp3R21aR23hR6tgoR2i39602408R3y5:SOUNDR5y122:assets%2Fmusic%2Fjuanjo_sound%20-%20FPS%20Menu%20Music%20Themes%20v.1.01%2Fjuanjo%20-%20FPS%20Menu%20Music%20Theme%202.wavR21aR25hR6tgoR2i62528468R3R24R5y122:assets%2Fmusic%2Fjuanjo_sound%20-%20FPS%20Menu%20Music%20Themes%20v.1.01%2Fjuanjo%20-%20FPS%20Menu%20Music%20Theme%203.wavR21aR26hR6tgoR2i45583892R3R24R5y122:assets%2Fmusic%2Fjuanjo_sound%20-%20FPS%20Menu%20Music%20Themes%20v.1.01%2Fjuanjo%20-%20FPS%20Menu%20Music%20Theme%204.wavR21aR27hR6tgoR2i43765808R3R24R5y122:assets%2Fmusic%2Fjuanjo_sound%20-%20FPS%20Menu%20Music%20Themes%20v.1.01%2Fjuanjo%20-%20FPS%20Menu%20Music%20Theme%205.wavR21aR28hR6tgoR2i33607862R3R24R5y118:assets%2Fmusic%2Fjuanjo_sound%20-%20FPS%20Menu%20Music%20Themes%20v.1.01%2Fjuanjo%20-%20FPS%20Menu%20Music%20Theme.wavR21aR29hR6tgoR0y117:assets%2Fmusic%2Fjuanjo_sound%20-%20FPS%20Menu%20Music%20Themes%20v.1.01%2FREADME%20--%20FPS%20Music%20--%20Terms.txtR2i1482R3R4R5R30R6tgoR0y36:assets%2Fmusic%2Fmusic-goes-here.txtR2zR3R4R5R31R6tgoR2i18720R3R19R5y34:assets%2Fsounds%2Fgrunt1-68324.mp3R21aR32hR6tgoR2i79411R3R19R5y32:assets%2Fsounds%2Flmg_fire01.mp3R21aR33hR6tgoR0y36:assets%2Fsounds%2Fsounds-go-here.txtR2zR3R4R5R34R6tgoR2i8220R3R19R5y26:flixel%2Fsounds%2Fbeep.mp3R21aR35y26:flixel%2Fsounds%2Fbeep.ogghR6tgoR2i39706R3R19R5y28:flixel%2Fsounds%2Fflixel.mp3R21aR37y28:flixel%2Fsounds%2Fflixel.ogghR6tgoR2i6840R3R24R5R36R21aR35R36hgoR2i33629R3R24R5R38R21aR37R38hgoR2i15744R3y4:FONTy9:classNamey35:__ASSET__flixel_fonts_nokiafc22_ttfR5y30:flixel%2Ffonts%2Fnokiafc22.ttfR6tgoR2i29724R3R39R40y36:__ASSET__flixel_fonts_monsterrat_ttfR5y31:flixel%2Ffonts%2Fmonsterrat.ttfR6tgoR0y33:flixel%2Fimages%2Fui%2Fbutton.pngR2i222R3R8R5R45R6tgoR0y36:flixel%2Fimages%2Flogo%2Fdefault.pngR2i484R3R8R5R46R6tgh","rootPath":null,"version":2,"libraryArgs":[],"libraryType":null}';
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
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_grass_png extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_idle_png extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_images_go_here_txt extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_shot_png extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_sky1_png extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_images_smoke_png extends flash.display.BitmapData { public function new () { super (0, 0, true, 0); } }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_music_bgm_mp3 extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_music_black_box_sudden_attack_edm_15551_mp3 extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_music_fps_power_217792_mp3 extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_music_juanjo_sound___fps_menu_music_themes_v_1_01_juanjo___fps_menu_music_theme_2_wav extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_music_juanjo_sound___fps_menu_music_themes_v_1_01_juanjo___fps_menu_music_theme_3_wav extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_music_juanjo_sound___fps_menu_music_themes_v_1_01_juanjo___fps_menu_music_theme_4_wav extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_music_juanjo_sound___fps_menu_music_themes_v_1_01_juanjo___fps_menu_music_theme_5_wav extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_music_juanjo_sound___fps_menu_music_themes_v_1_01_juanjo___fps_menu_music_theme_wav extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_music_juanjo_sound___fps_menu_music_themes_v_1_01_readme____fps_music____terms_txt extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_music_music_goes_here_txt extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_sounds_grunt1_68324_mp3 extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_sounds_lmg_fire01_mp3 extends null { }
@:keep @:bind @:noCompletion #if display private #end class __ASSET__assets_sounds_sounds_go_here_txt extends null { }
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
@:keep @:image("assets/images/grass.png") @:noCompletion #if display private #end class __ASSET__assets_images_grass_png extends lime.graphics.Image {}
@:keep @:image("assets/images/Idle.png") @:noCompletion #if display private #end class __ASSET__assets_images_idle_png extends lime.graphics.Image {}
@:keep @:file("assets/images/images-go-here.txt") @:noCompletion #if display private #end class __ASSET__assets_images_images_go_here_txt extends haxe.io.Bytes {}
@:keep @:image("assets/images/Shot.png") @:noCompletion #if display private #end class __ASSET__assets_images_shot_png extends lime.graphics.Image {}
@:keep @:image("assets/images/sky1.png") @:noCompletion #if display private #end class __ASSET__assets_images_sky1_png extends lime.graphics.Image {}
@:keep @:image("assets/images/smoke.png") @:noCompletion #if display private #end class __ASSET__assets_images_smoke_png extends lime.graphics.Image {}
@:keep @:file("assets/music/bgm.mp3") @:noCompletion #if display private #end class __ASSET__assets_music_bgm_mp3 extends haxe.io.Bytes {}
@:keep @:file("assets/music/black-box-sudden-attack-edm-15551.mp3") @:noCompletion #if display private #end class __ASSET__assets_music_black_box_sudden_attack_edm_15551_mp3 extends haxe.io.Bytes {}
@:keep @:file("assets/music/fps-power-217792.mp3") @:noCompletion #if display private #end class __ASSET__assets_music_fps_power_217792_mp3 extends haxe.io.Bytes {}
@:keep @:file("assets/music/juanjo_sound - FPS Menu Music Themes v.1.01/juanjo - FPS Menu Music Theme 2.wav") @:noCompletion #if display private #end class __ASSET__assets_music_juanjo_sound___fps_menu_music_themes_v_1_01_juanjo___fps_menu_music_theme_2_wav extends haxe.io.Bytes {}
@:keep @:file("assets/music/juanjo_sound - FPS Menu Music Themes v.1.01/juanjo - FPS Menu Music Theme 3.wav") @:noCompletion #if display private #end class __ASSET__assets_music_juanjo_sound___fps_menu_music_themes_v_1_01_juanjo___fps_menu_music_theme_3_wav extends haxe.io.Bytes {}
@:keep @:file("assets/music/juanjo_sound - FPS Menu Music Themes v.1.01/juanjo - FPS Menu Music Theme 4.wav") @:noCompletion #if display private #end class __ASSET__assets_music_juanjo_sound___fps_menu_music_themes_v_1_01_juanjo___fps_menu_music_theme_4_wav extends haxe.io.Bytes {}
@:keep @:file("assets/music/juanjo_sound - FPS Menu Music Themes v.1.01/juanjo - FPS Menu Music Theme 5.wav") @:noCompletion #if display private #end class __ASSET__assets_music_juanjo_sound___fps_menu_music_themes_v_1_01_juanjo___fps_menu_music_theme_5_wav extends haxe.io.Bytes {}
@:keep @:file("assets/music/juanjo_sound - FPS Menu Music Themes v.1.01/juanjo - FPS Menu Music Theme.wav") @:noCompletion #if display private #end class __ASSET__assets_music_juanjo_sound___fps_menu_music_themes_v_1_01_juanjo___fps_menu_music_theme_wav extends haxe.io.Bytes {}
@:keep @:file("assets/music/juanjo_sound - FPS Menu Music Themes v.1.01/README -- FPS Music -- Terms.txt") @:noCompletion #if display private #end class __ASSET__assets_music_juanjo_sound___fps_menu_music_themes_v_1_01_readme____fps_music____terms_txt extends haxe.io.Bytes {}
@:keep @:file("assets/music/music-goes-here.txt") @:noCompletion #if display private #end class __ASSET__assets_music_music_goes_here_txt extends haxe.io.Bytes {}
@:keep @:file("assets/sounds/grunt1-68324.mp3") @:noCompletion #if display private #end class __ASSET__assets_sounds_grunt1_68324_mp3 extends haxe.io.Bytes {}
@:keep @:file("assets/sounds/lmg_fire01.mp3") @:noCompletion #if display private #end class __ASSET__assets_sounds_lmg_fire01_mp3 extends haxe.io.Bytes {}
@:keep @:file("assets/sounds/sounds-go-here.txt") @:noCompletion #if display private #end class __ASSET__assets_sounds_sounds_go_here_txt extends haxe.io.Bytes {}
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