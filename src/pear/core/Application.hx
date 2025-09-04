package pear.core;

import pear.core.Engine;
import stb.Image;
import pear.system.backends.SoundBackend;
import sdl.Types.SDLEvent;

@:autoBuild(pear.core.macro.ApplicationMacro.build())
class Application {
    public var width:Int;
    public var height:Int;

    public function new(title:String, width:Int, height:Int, ?fps:Int = 60) {
        this.width = width;
        this.height = height;

        
        Engine.application = cast this;
        Engine.init(title, width, height, fps);
        Engine.onInit = onInit;
        Engine.onLoop = onLoop;
        Engine.onQuit = onQuit;
        Engine.onEvent = onEvent;
        SoundBackend.init();
    }

	public function onInit() {}

	public function onLoop(dt:Float) {}

	public function onQuit() {}

	public function onEvent(event:SDLEvent) {}

    public function onResize(width:Int, height:Int) {
        
    }
}
