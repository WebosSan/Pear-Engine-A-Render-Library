package pear.system.backends;

import pear.sound.Sound;
import al.AL;
import al.ALC;

class SoundBackend {
	public static var device:Device;
	public static var context:Context;
	public static var initialized:Bool = false;

    public static var sounds:Array<Sound> = [];

	public static function init():Void {
		if (initialized)
			return;

		var defaultDevice:String = ALC.getString(null, ALC.DEFAULT_DEVICE_SPECIFIER);
		device = ALC.openDevice(defaultDevice);

		if (device == null) {
			trace('Failed to open an OpenAL device.');
			return;
		}

		context = ALC.createContext(device, null);

		if (!ALC.makeContextCurrent(context)) {
			trace('Failed to create OpenAL context.');
			return;
		}

		var error:Int = AL.getError();

		if (error != AL.NO_ERROR) {
			trace('Failed to make OpenAL context current. Error: ${error}');
			return;
		}

		AL.listener3f(AL.POSITION, 0, 0, 0);
		AL.listener3f(AL.VELOCITY, 0, 0, 0);

		var orientationVectors:Array<Single> = [
			1, 0, 0,
			0, 1, 0,
		];

		AL.listenerfv(AL.ORIENTATION, cpp.NativeArray.address(orientationVectors, 0));

		initialized = true;
	}

	public static function dispose():Void {
        for (sound in sounds){
            sound.dispose();
        }
        
		ALC.makeContextCurrent(null);
		ALC.destroyContext(context);
		ALC.closeDevice(device);

		device = null;
		context = null;
		initialized = false;
	}
}
