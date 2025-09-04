package pear.display;

import cpp.ConstPointer;
import pear.utils.formats.ImageFormat;
import haxe.io.Bytes;
import pear.math.Rectangle;
import pear.math.Vector2;
import cpp.Native;
import stb.Image;
import cpp.RawPointer;
import cpp.UInt8;
import cpp.Char;
import cpp.UInt32;
import cpp.Star;
import cpp.Pointer;
import glad.Glad;
import pear.utils.Color;

using pear.utils.extensions.BytesTools;

class BitmapData {
	/**
	 * Gl Texture Id
	 */
	@:noCompletion public var id:GlUInt = 0;

	public var width:Int;
	public var height:Int;

	public var pixels:RawPointer<UInt8>;
	public var transparent:Bool;

	public function new(width:Int, height:Int, ?color:Color = 0xFFFFFFFF, ?transparent:Bool = true) {
		this.width = width;
		this.height = height;
		this.transparent = transparent;

		final pixelCount:Int = width * height * 4;
		pixels = untyped __cpp__("new unsigned char[{0}]", pixelCount);

		if (color == 0xFFFFFFFF) {
			untyped __cpp__("memset({0}, 255, {1})", pixels, pixelCount);
		} else if (color == 0x00000000) {
			untyped __cpp__("memset({0}, 0, {1})", pixels, pixelCount);
		} else {
			final colorData:Array<Int> = color;
			for (i in 0...width * height) {
				final offset:Int = i * 4;
				untyped __cpp__("
                    {0}[{1}] = {2};
                    {0}[{3}] = {4};
                    {0}[{5}] = {6};
                    {0}[{7}] = {8};
                ", pixels, offset, colorData[0], offset
					+ 1,
					colorData[1], offset
					+ 2, colorData[2], offset
					+ 3, colorData[3]);
			}
		}

		setupTexture();
	}

	private function setupTexture():Void {
		final p:RawPointer<UInt8> = pixels;

		Glad.genTextures(1, Pointer.addressOf(id));
		activate();
		Glad.texParameteri(Glad.TEXTURE_2D, Glad.TEXTURE_MIN_FILTER, Glad.LINEAR);
		Glad.texParameteri(Glad.TEXTURE_2D, Glad.TEXTURE_MAG_FILTER, Glad.LINEAR);
		Glad.texParameteri(Glad.TEXTURE_2D, Glad.TEXTURE_WRAP_S, Glad.CLAMP_TO_EDGE);
		Glad.texParameteri(Glad.TEXTURE_2D, Glad.TEXTURE_WRAP_T, Glad.CLAMP_TO_EDGE);

		Glad.texImage2D(Glad.TEXTURE_2D, 0, transparent ? Glad.RGBA : Glad.RGB, width, height, 0, transparent ? Glad.RGBA : Glad.RGB, Glad.UNSIGNED_BYTE, p);
	}

	public function getPixel(x:Int, y:Int):Color {
		if (x < 0 || x >= width || y < 0 || y >= height) {
			return Color.TRANSPARENT;
		}

		final invertedY:Int = height - 1 - y;
		final index:Int = (invertedY * width + x) * 4;
		final r:UInt8 = untyped __cpp__("{0}[{1}]", pixels, index);
		final g:UInt8 = untyped __cpp__("{0}[{1}]", pixels, index + 1);
		final b:UInt8 = untyped __cpp__("{0}[{1}]", pixels, index + 2);
		final a:UInt8 = untyped __cpp__("{0}[{1}]", pixels, index + 3);

		return Color.fromRGB(r, g, b, a);
	}

	public function setPixel(x:Int, y:Int, color:Color):Void {
		if (x < 0 || x >= width || y < 0 || y >= height) {
			return;
		}

		final colorData:Array<Int> = color;
		final invertedY:Int = height - 1 - y;
		final index:Int = (invertedY * width + x) * 4;

		untyped __cpp__("
			{0}[{1}] = {2};
			{0}[{3}] = {4};
			{0}[{5}] = {6};
			{0}[{7}] = {8};
		", pixels, index, colorData[0], index
			+ 1, colorData[1],
			index
			+ 2, colorData[2], index
			+ 3, colorData[3]);

		updateTexture();
	}

	public function fillRect(x:Int, y:Int, width:Int, height:Int, color:Color):Void {
		if (width <= 0 || height <= 0)
			return;

		final startX:Int = x < 0 ? 0 : x;
		final startY:Int = y < 0 ? 0 : y;
		final endX:Int = (x + width) > this.width ? this.width : (x + width);
		final endY:Int = (y + height) > this.height ? this.height : (y + height);

		final actualWidth:Int = endX - startX;
		final actualHeight:Int = endY - startY;

		if (actualWidth <= 0 || actualHeight <= 0)
			return;

		final colorData:Array<Int> = color;

		final rowBuffer:RawPointer<UInt8> = untyped __cpp__("new unsigned char[{0}]", actualWidth * 4);
		for (i in 0...actualWidth) {
			final offset:Int = i * 4;
			untyped __cpp__("
                {0}[{1}] = {2};
                {0}[{3}] = {4};
                {0}[{5}] = {6};
                {0}[{7}] = {8};
            ", rowBuffer, offset, colorData[0], offset
				+ 1,
				colorData[1], offset
				+ 2, colorData[2], offset
				+ 3, colorData[3]);
		}

		for (py in startY...endY) {
			final invertedY:Int = this.height - 1 - py;
			final destStartIndex:Int = (invertedY * this.width + startX) * 4;

			untyped __cpp__("
                memcpy({0} + {1}, {2}, {3} * 4);
            ", pixels, destStartIndex, rowBuffer, actualWidth);
		}

		untyped __cpp__("delete[] {0}", rowBuffer);
		updateTexture();
	}

	public function copyPixels(source:BitmapData, destX:Int = 0, destY:Int = 0, sourceRect:Rectangle = null):Void {
		if (source == null)
			return;
	
		var srcX:Int = 0;
		var srcY:Int = 0;
		var copyWidth:Int = source.width;
		var copyHeight:Int = source.height;
	
		if (sourceRect != null) {
			srcX = Std.int(sourceRect.x);
			srcY = Std.int(sourceRect.y);
			copyWidth = Std.int(sourceRect.width);
			copyHeight = Std.int(sourceRect.height);
	
			if (srcX < 0) {
				copyWidth += srcX;
				srcX = 0;
			}
			if (srcY < 0) {
				copyHeight += srcY;
				srcY = 0;
			}
			if (srcX + copyWidth > source.width) {
				copyWidth = source.width - srcX;
			}
			if (srcY + copyHeight > source.height) {
				copyHeight = source.height - srcY;
			}
		}
	
		destX = destX < 0 ? 0 : destX;
		destY = destY < 0 ? 0 : destY;
	
		final actualWidth:Int = Std.int(Math.min(copyWidth, width - destX));
		final actualHeight:Int = Std.int(Math.min(copyHeight, height - destY));
	
		if (actualWidth <= 0 || actualHeight <= 0)
			return;
	
		for (row in 0...actualHeight) {
			final sourceY:Int = srcY + row;
			final destYRow:Int = destY + row;
	
			final sourceInvertedY:Int = source.height - 1 - sourceY;
			final destInvertedY:Int = height - 1 - destYRow;
	
			final sourceStartIndex:Int = (sourceInvertedY * source.width + srcX) * 4;
			final destStartIndex:Int   = (destInvertedY * width + destX) * 4;
	
			for (col in 0...actualWidth) {
				var si = sourceStartIndex + col * 4;
				var di = destStartIndex + col * 4;
	
				var sr = source.pixels[si    ];
				var sg = source.pixels[si + 1];
				var sb = source.pixels[si + 2];
				var sa = source.pixels[si + 3] / 255.0;
	
				var dr = pixels[di    ];
				var dg = pixels[di + 1];
				var db = pixels[di + 2];
				var da = pixels[di + 3] / 255.0;
	
				pixels[di    ] = Std.int(sr * sa + dr * (1 - sa));
				pixels[di + 1] = Std.int(sg * sa + dg * (1 - sa));
				pixels[di + 2] = Std.int(sb * sa + db * (1 - sa));
				pixels[di + 3] = Std.int((sa + da * (1 - sa)) * 255);
			}
		}
	
		updateTexture();
	}	

	public function draw(
		source:BitmapData,
		transform:pear.math.Matrix4x4,
		?sourceRect:Rectangle = null
	):Void {
		if (source == null) return;
	
		var srcX = 0, srcY = 0;
		var copyWidth = source.width;
		var copyHeight = source.height;
	
		if (sourceRect != null) {
			srcX = Std.int(sourceRect.x);
			srcY = Std.int(sourceRect.y);
			copyWidth = Std.int(sourceRect.width);
			copyHeight = Std.int(sourceRect.height);
		}
	
		// Reusar vectores para no crear objetos por cada píxel
		var pos = new pear.math.Vector4(0, 0, 0, 1);
		var dst = new pear.math.Vector4(0, 0, 0, 1);
	
		for (y in 0...copyHeight) {
			for (x in 0...copyWidth) {
				var sx = srcX + x;
				var sy = srcY + y;
	
				// leer color directamente
				var sIndex = ((source.height - 1 - sy) * source.width + sx) * 4;
				var sr:UInt8 = source.pixels[sIndex    ];
				var sg:UInt8 = source.pixels[sIndex + 1];
				var sb:UInt8 = source.pixels[sIndex + 2];
				var sa:Float = source.pixels[sIndex + 3] / 255.0;
	
				if (sa <= 0) continue; // completamente transparente
	
				// aplicar transformación
				pos.x = x;
				pos.y = y;
				pos.z = 0;
				pos.w = 1;
				dst = transform.transformVec4(pos);
	
				var dx = Std.int(dst.x);
				var dy = Std.int(dst.y);
	
				if (dx < 0 || dx >= this.width || dy < 0 || dy >= this.height) continue;
	
				var dIndex = ((this.height - 1 - dy) * this.width + dx) * 4;
	
				var dr:UInt8 = pixels[dIndex    ];
				var dg:UInt8 = pixels[dIndex + 1];
				var db:UInt8 = pixels[dIndex + 2];
				var da:Float = pixels[dIndex + 3] / 255.0;
	
				// alpha blending directo
				pixels[dIndex    ] = Std.int(sr * sa + dr * (1 - sa));
				pixels[dIndex + 1] = Std.int(sg * sa + dg * (1 - sa));
				pixels[dIndex + 2] = Std.int(sb * sa + db * (1 - sa));
				pixels[dIndex + 3] = Std.int((sa + da * (1 - sa)) * 255);
			}
		}
	
		// actualizar textura SOLO una vez
		updateTexture();
	}
	
	

	public function clear(color:Color = 0x00000000):Void {
		final colorData:Array<Int> = color;
		final pixelCount:Int = width * height;

		for (i in 0...pixelCount) {
			final offset:Int = i * 4;
			untyped __cpp__("
                {0}[{1}] = {2};
                {0}[{3}] = {4};
                {0}[{5}] = {6};
                {0}[{7}] = {8};
            ", pixels, offset, colorData[0], offset
				+ 1,
				colorData[1], offset
				+ 2, colorData[2], offset
				+ 3, colorData[3]);
		}

		updateTexture();
	}

	public function updateTexture():Void {
		activate();
		final p:RawPointer<UInt8> = pixels;
		Glad.texSubImage2D(Glad.TEXTURE_2D, 0, 0, 0, width, height, transparent ? Glad.RGBA : Glad.RGB, Glad.UNSIGNED_BYTE, p);
	}

	public function activate():Void {
		Glad.bindTexture(Glad.TEXTURE_2D, id);
	}

	public function deactivate():Void {
		Glad.bindTexture(Glad.TEXTURE_2D, 0);
	}

	public function dispose():Void {
		Glad.deleteTextures(1, Pointer.addressOf(id));
		untyped __cpp__("delete[] {0}", pixels);
	}

	public static function fromPath(path:String):BitmapData {
		Image.setFlipVerticallyOnLoad(1);
		var width:Int = 0;
		var height:Int = 0;
		var channels:Int = 0;

		var data:Star<UChar> = Image.load(path, Pointer.addressOf(width), Pointer.addressOf(height), Pointer.addressOf(channels), 4);

		var b:BitmapData = new BitmapData(width, height, Color.TRANSPARENT);

		final pixelCount:Int = width * height * 4;

		untyped  __cpp__ ("memcpy({0}, {1}, {2})", b.pixels, data, pixelCount);
		Image.freeImage(data);
		
		b.updateTexture();
		b.deactivate();

		return b;
	}

	public static function fromBytes(bytes:Bytes):BitmapData {
		var f:ImageFormat = bytes.detectImageFormat();

		switch (f) {
			case PNG:
				var reader = new format.png.Reader(new haxe.io.BytesInput(bytes));
				var data = reader.read();
				var header = format.png.Tools.getHeader(data);
				var rgbaBytes = format.png.Tools.extract32(data);

				var width = header.width;
				var height = header.height;
				var src = rgbaBytes.getData();

				var b = new BitmapData(width, height, Color.TRANSPARENT);

				for (y in 0...height) {
					var srcRow = y * width * 4;
					var dstRow = (height - 1 - y) * width * 4;

					for (x in 0...width) {
						var si = srcRow + x * 4;
						var di = dstRow + x * 4;

						var r = src[si];
						var g = src[si + 1];
						var bl = src[si + 2];
						var a = src[si + 3];

						untyped __cpp__("{0}[{1}] = {2}", b.pixels, di, bl);
						untyped __cpp__("{0}[{1}] = {2}", b.pixels, di + 1, g);
						untyped __cpp__("{0}[{1}] = {2}", b.pixels, di + 2, r);
						untyped __cpp__("{0}[{1}] = {2}", b.pixels, di + 3, a);
					}
				}

				b.updateTexture();
				b.deactivate();
				return b;

			case BMP:
				var input = new haxe.io.BytesInput(bytes);

				var magic = input.readString(2);
				if (magic != "BM")
					throw "Invalid BMP";

				input.readInt32();
				input.readInt16();
				input.readInt16(); 
				var pixelOffset = input.readInt32();

				var headerSize = input.readInt32();

				var width = input.readInt32();
				var height = input.readInt32();
				var planes = input.readInt16();
				var bitCount = input.readInt16();
				var imageSize = input.readInt32();

				input.read(pixelOffset - 14 - 4 - 24); 

				var b = new BitmapData(width, height, Color.TRANSPARENT);
				var rowStride = Std.int(Math.ceil((width * (bitCount / 8)) / 4) * 4);

				for (y in 0...height) {
					var srcRow = y * rowStride;
					input.position = pixelOffset + srcRow;

					for (x in 0...width) {
						var b0 = input.readByte();
						var g0 = input.readByte();
						var r0 = input.readByte();
						var a0 = if (bitCount == 32) input.readByte() else 255;

						var di = (y * width + x) * 4;

						untyped __cpp__("{0}[{1}] = {2}", b.pixels, di, r0);
						untyped __cpp__("{0}[{1}] = {2}", b.pixels, di + 1, g0);
						untyped __cpp__("{0}[{1}] = {2}", b.pixels, di + 2, b0);
						untyped __cpp__("{0}[{1}] = {2}", b.pixels, di + 3, a0);
					}
				}

				b.updateTexture();
				b.deactivate();
				return b;

			default:
				throw "Unsopported Image Format";
		}
	}

	private static function fromRGBABytes(src:haxe.io.BytesData, width:Int, height:Int):BitmapData {
		var b = new BitmapData(width, height, Color.TRANSPARENT);
		var pixelCount = width * height * 4;

		for (i in 0...pixelCount) {
			untyped __cpp__("{0}[{1}] = {2}[{1}]", b.pixels, i, src);
		}

		b.updateTexture();
		b.deactivate();
		return b;
	}
}
