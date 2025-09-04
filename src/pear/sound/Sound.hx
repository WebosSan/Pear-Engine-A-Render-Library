package pear.sound;

import pear.system.backends.SoundBackend;
import cpp.Pointer;
import cpp.UInt32;
import sys.io.File;
import pear.utils.helpers.OneOfTwo;
import haxe.io.BytesData;
import al.AL;
import haxe.io.BytesInput;
import pear.utils.formats.SoundFormat;
import haxe.io.Bytes;

using pear.utils.extensions.BytesTools;

typedef SoundSource = OneOfTwo<Bytes, String>;

class Sound {
	public var data:BytesData;
	public var source(get, default):UInt32;
	public var buffer(get, default):UInt32;

	private var _buffer:Array<Int> = [];
	private var _source:Array<Int> = [];

	@:isVar public var x(get, set):Float = 0;
	@:isVar public var y(get, set):Float = 0;
	@:isVar public var z(get, set):Float = 0;

	@:isVar public var looping(get, set):Bool;
	@:isVar public var pitch(get, set):Float;
	@:isVar public var volume(get, set):Float;
	@:isVar public var time(get, set):Float;
	@:isVar public var playing(get, set):Bool;

	public function new(source:SoundSource, ?volume:Float = 1.0, ?loop:Bool = false) {
		if (!SoundBackend.initialized) {
			SoundBackend.init();
		}
		
		var soundData:SoundData = SoundHelper.loadBytes(Std.isOfType(source, Bytes) ? source : File.getBytes(source));
		data = soundData.data;
		
		AL.genBuffers(1, _buffer);
		AL.bufferData(buffer, soundData.format, data, data.length, soundData.samplingRate);
		AL.genSources(1, _source);

		x = 0;
		y = 0;
		z = 0;

		// Doppler shit, i dont care, code it yourself
		AL.source3f(this.source, AL.VELOCITY, 0, 0, 0);

		AL.sourcei(this.source, AL.BUFFER, buffer);

		this.volume = volume;
		this.looping = loop;

        SoundBackend.sounds.push(this);
	}

	public function play(resetTime:Bool = false):Sound {
		if (resetTime) {
			time = 0;
		}

		AL.sourcePlay(source);

		return this;
	}

	public function stop(resetTime:Bool = false):Sound {
		AL.sourceStop(source);

		if (resetTime) {
			time = 0;
		}

		return this;
	}

	public function pause():Sound {
		AL.sourcePause(source);

		return this;
	}

	public function dispose():Void {
		stop();

		AL.deleteSources(1, source);
		AL.deleteBuffers(1, buffer);
	}

	// Some Getters and Setters

	private function get_x():Float {
		var x:Single = 0;
		var y:Single = 0;
		var z:Single = 0;
		AL.getSource3f(this.source, AL.POSITION, Pointer.addressOf(x), Pointer.addressOf(y), Pointer.addressOf(z));
		return x;
	}

	private function set_x(v:Float):Float {
		AL.source3f(this.source, AL.POSITION, v, y, z);
		return x;
	}

	private function get_y():Float {
		var x:Single = 0;
		var y:Single = 0;
		var z:Single = 0;
		AL.getSource3f(this.source, AL.POSITION, Pointer.addressOf(x), Pointer.addressOf(y), Pointer.addressOf(z));
		return y;
	}

	private function set_y(v:Float):Float {
		AL.source3f(this.source, AL.POSITION, x, v, z);
		return y;
	}

	private function get_z():Float {
		var x:Single = 0;
		var y:Single = 0;
		var z:Single = 0;
		AL.getSource3f(this.source, AL.POSITION, Pointer.addressOf(x), Pointer.addressOf(y), Pointer.addressOf(z));
		return z;
	}

	private function set_z(v:Float):Float {
		AL.source3f(this.source, AL.POSITION, x, y, v);
		return z;
	}

	private function set_looping(value:Bool):Bool {
		AL.sourcei(source, AL.LOOPING, value ? AL.TRUE : AL.FALSE);

		return looping;
	}

	private function get_looping():Bool {
		var value:Int = 0;
		AL.getSourcei(source, AL.LOOPING, Pointer.addressOf(value));

		return value == AL.TRUE ? true : false;
	}

	private function set_pitch(value:Float):Float {
		AL.sourcef(source, AL.PITCH, value);

		return pitch = value;
	}

	private function get_pitch():Float {
		var value:Single = 0;
		AL.getSourcef(source, AL.PITCH, Pointer.addressOf(value));

		return value;
	}

	private function set_volume(value:Float):Float {
		AL.sourcef(source, AL.GAIN, value);

		return volume = value;
	}

	private function get_volume():Float {
		var value:Single = 0;
		AL.getSourcef(source, AL.GAIN, Pointer.addressOf(value));

		return value;
	}

	private function get_time():Float {
		var _time:Single = 0;

		AL.getSourcef(source, AL.SEC_OFFSET, Pointer.addressOf(_time));

		return _time;
	}

	private function set_time(value:Float):Float {
		AL.sourcef(source, AL.SEC_OFFSET, value);

		return time;
	}

	private function get_playing():Bool {
		var _playing:Bool = false;
		var state:Int = 0;

		AL.getSourcei(source, AL.SOURCE_STATE, cpp.Pointer.addressOf(state));

		if (state == AL.PLAYING) {
			_playing = true;
		}

		return _playing;
	}

	private function set_playing(value:Bool):Bool {
		if (value) {
			play();
		} else {
			pause();
		}

		return playing;
	}

	private function get_source():Int {
		return _source[0];
	}
	
	private function get_buffer():Int {
		return _buffer[0];
	}
}

class SoundHelper {
	public static function loadBytes(bytes:Bytes):SoundData {
		var data:BytesData;

		var soundFormat:SoundFormat = bytes.detectSoundFormat();
		var format:Int;
		var samplingRate:Int;

		switch (soundFormat) {
			case WAV:
				var wav:format.wav.Data.WAVE = new format.wav.Reader(new BytesInput(bytes)).read();
				format = switch (wav.header.channels) {
					case 1:
						switch (wav.header.bitsPerSample) {
							case 8:
								AL.FORMAT_MONO8;
							case 16:
								AL.FORMAT_MONO16;
							default:
								-1;
						}
					case 2:
						switch (wav.header.bitsPerSample) {
							case 8:
								AL.FORMAT_STEREO8;
							case 16:
								AL.FORMAT_STEREO16;
							default:
								-1;
						}
					default:
						-1;
				}

				data = wav.data.getData();
				samplingRate = wav.header.samplingRate;

			default:
				throw "Unsopported Sound Format";
		}

		return {
			data: data,
			format: format,
			samplingRate: samplingRate
		};
	}
}

typedef SoundData = {
	data:BytesData,
	format:Int,
	samplingRate:Int
}
