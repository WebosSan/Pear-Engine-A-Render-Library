package pear.utils.extensions;

import pear.utils.formats.SoundFormat;
import pear.utils.formats.ImageFormat;
import haxe.io.Bytes;

class ByteTools {
	public static inline function getInt32LE(bytes:Bytes, pos:Int):Int {
		return bytes.get(pos) | (bytes.get(pos + 1) << 8) | (bytes.get(pos + 2) << 16) | (bytes.get(pos + 3) << 24);
	}

	public static inline function getInt32BE(bytes:Bytes, pos:Int):Int {
		return (bytes.get(pos) << 24) | (bytes.get(pos + 1) << 16) | (bytes.get(pos + 2) << 8) | bytes.get(pos + 3);
	}

	public static function detectImageFormat(bytes:Bytes):ImageFormat {
		if (bytes.length < 4)
			return UNKNOWN;

		// PNG → 89 50 4E 47
		if (bytes.get(0) == 0x89 && bytes.get(1) == 0x50 && bytes.get(2) == 0x4E && bytes.get(3) == 0x47) {
			return PNG;
		}
		// JPEG → FF D8 FF
		if (bytes.get(0) == 0xFF && bytes.get(1) == 0xD8 && bytes.get(2) == 0xFF) {
			return JPEG;
		}
		// BMP → "BM"
		if (bytes.get(0) == 0x42 && bytes.get(1) == 0x4D) {
			return BMP;
		}
		// GIF → "GIF8"
		if (bytes.get(0) == 0x47 && bytes.get(1) == 0x49 && bytes.get(2) == 0x46 && bytes.get(3) == 0x38) {
			return GIF;
		}
		// TIFF → II*00 o MM00*
		if ((bytes.get(0) == 0x49 && bytes.get(1) == 0x49 && bytes.get(2) == 0x2A && bytes.get(3) == 0x00)
			|| (bytes.get(0) == 0x4D && bytes.get(1) == 0x4D && bytes.get(2) == 0x00 && bytes.get(3) == 0x2A)) {
			return TIFF;
		}

		return UNKNOWN;
	}

    public static function detectSoundFormat(bytes:Bytes):SoundFormat {
        if (isWAV(bytes)) return WAV;
        if (isMP3(bytes)) return MP3;
        if (isOGG(bytes)) return OGG;
        if (isFLAC(bytes)) return FLAC;
        if (isAAC(bytes)) return AAC;
        return UNKNOWN;
    }

    private static function isWAV(bytes:Bytes):Bool {
        if (bytes.length < 44)
            return false; 

        // Check RIFF Header
        var riffHeader = bytes.getString(0, 4);
        if (riffHeader != "RIFF")
            return false;

        // Check WAVE Format
        var waveFormat = bytes.getString(8, 4);
        if (waveFormat != "WAVE")
            return false;

        var hasFmtChunk = false;
        var pos = 12;

        while (pos + 8 <= bytes.length) {
            var chunkId = bytes.getString(pos, 4);
            var chunkSize = bytes.getInt32(pos + 4);

            if (chunkId == "fmt ") {
                hasFmtChunk = true;
                break;
            }

            pos += 8 + chunkSize;
            if (pos >= bytes.length)
                break;
        }

        return hasFmtChunk;
    }

    private static function isMP3(bytes:Bytes):Bool {
        if (bytes.length < 3) return false;

        // MP3 files usually start with frame sync 0xFFE or 0xFFF
        // First byte: 0xFF, second byte: 0xFB or 0xFA or 0xF3, etc.
        var firstByte = bytes.get(0);
        var secondByte = bytes.get(1);

        // Check sync word: 1111 1111 1111 (0xFFF) or 1111 1111 1110 (0xFFE)
        if (firstByte == 0xFF && (secondByte & 0xE0) == 0xE0) {
            // Check if it's not an ID3 tag
            if (bytes.length >= 10 && bytes.getString(0, 3) == "ID3") {
                return false; // It's an ID3 tag, not MP3 frame
            }
            return true;
        }

        // Also check for ID3 tag at the beginning
        if (bytes.length >= 10 && bytes.getString(0, 3) == "ID3") {
            return true;
        }

        return false;
    }

    private static function isOGG(bytes:Bytes):Bool {
        if (bytes.length < 4) return false;

        // OGG files start with "OggS"
        var oggHeader = bytes.getString(0, 4);
        return oggHeader == "OggS";
    }

    private static function isFLAC(bytes:Bytes):Bool {
        if (bytes.length < 4) return false;

        // FLAC files start with "fLaC"
        var flacHeader = bytes.getString(0, 4);
        return flacHeader == "fLaC";
    }

    private static function isAAC(bytes:Bytes):Bool {
        if (bytes.length < 8) return false;

        // AAC can have different signatures:
        // 1. ADTS header: 0xFFF
        // 2. ADIF header: "ADIF"
        
        // Check ADTS header (similar to MP3 but with different profile)
        var firstByte = bytes.get(0);
        var secondByte = bytes.get(1);
        
        if (firstByte == 0xFF && (secondByte & 0xF0) == 0xF0) {
            // It's an ADTS frame
            return true;
        }

        // Check ADIF header
        if (bytes.length >= 4 && bytes.getString(0, 4) == "ADIF") {
            return true;
        }

        return false;
    }
    // Additional function for more specific format detection
    public static function detectDetailedFormat(bytes:Bytes):String {
        if (isWAV(bytes)) {
            // Try to detect specific WAV codec
            var pos = 12;
            while (pos + 8 <= bytes.length) {
                var chunkId = bytes.getString(pos, 4);
                if (chunkId == "fmt ") {
                    var formatCode = bytes.getUInt16(pos + 8);
                    return switch (formatCode) {
                        case 1: "WAV (PCM)";
                        case 6: "WAV (A-law)";
                        case 7: "WAV (μ-law)";
                        case 17: "WAV (IMA ADPCM)";
                        case 20: "WAV (MP3)";
                        case 85: "WAV (MP3)";
                        default: 'WAV (Format: $formatCode)';
                    }
                }
                var chunkSize = bytes.getInt32(pos + 4);
                pos += 8 + chunkSize;
            }
            return "WAV";
        }
        if (isMP3(bytes)) return "MP3";
        if (isOGG(bytes)) return "OGG (Vorbis/Theora)";
        if (isFLAC(bytes)) return "FLAC";
        if (isAAC(bytes)) return "AAC";
        return "UNKNOWN";
    }

    public static function getAudioInfo(bytes:Bytes):{format:SoundFormat, size:Int, details:String} {
        return {
            format: detectSoundFormat(bytes),
            size: bytes.length,
            details: detectDetailedFormat(bytes)
        };
    }
}
