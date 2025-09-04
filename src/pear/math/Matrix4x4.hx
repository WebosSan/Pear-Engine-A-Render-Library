package pear.math;

import pear.math.Vector4;
import pear.math.Vector3;

#if cpp
import cpp.RawPointer;
#end

@:forward
abstract Matrix4x4(BaseMatrix4x4) to BaseMatrix4x4 from BaseMatrix4x4 {
	public inline function new(val:Float = 1.0) {
		this = new BaseMatrix4x4(val);
	}

	@:op(A * B)
	public static inline function multiplyOp(a:Matrix4x4, b:Matrix4x4):Matrix4x4 {
		return a.clone().multiply(b);
	}

	public static function identity():BaseMatrix4x4 {
		return new BaseMatrix4x4(1.0);
	}

	public static function ortho(left:Float, right:Float, bottom:Float, top:Float, near:Float, far:Float):BaseMatrix4x4 {
		return BaseMatrix4x4.ortho(left, right, bottom, top, near, far);
	}

	public static function perspective(fov:Float, aspect:Float, near:Float, far:Float):BaseMatrix4x4 {
		return BaseMatrix4x4.perspective(fov, aspect, near, far);
	}

	public static function lookAt(eye:Vector3, center:Vector3, up:Vector3):BaseMatrix4x4 {
		return BaseMatrix4x4.lookAt(eye, center, up);
	}
}

class BaseMatrix4x4 {
	public var vecs:Array<Vector4>;

	public function new(val:Float = 1.0) {
		vecs = [
			new Vector4(val, 0.0, 0.0, 0.0),
			new Vector4(0.0, val, 0.0, 0.0),
			new Vector4(0.0, 0.0, val, 0.0),
			new Vector4(0.0, 0.0, 0.0, val)
		];
	}

	public function clone():BaseMatrix4x4 {
		var m = new BaseMatrix4x4(0.0);
		for (i in 0...4) m.vecs[i] = cast this.vecs[i].clone();
		return m;
	}

	public function copyFrom(other:BaseMatrix4x4):BaseMatrix4x4 {
		for (i in 0...4) this.vecs[i].copyFrom(other.vecs[i]);
		return this;
	}

	inline function get(row:Int, col:Int):Float {
		switch (row) {
			case 0: return switch (col) { case 0: vecs[0].x; case 1: vecs[1].x; case 2: vecs[2].x; case _: vecs[3].x; }
			case 1: return switch (col) { case 0: vecs[0].y; case 1: vecs[1].y; case 2: vecs[2].y; case _: vecs[3].y; }
			case 2: return switch (col) { case 0: vecs[0].z; case 1: vecs[1].z; case 2: vecs[2].z; case _: vecs[3].z; }
			default: return switch (col) { case 0: vecs[0].w; case 1: vecs[1].w; case 2: vecs[2].w; case _: vecs[3].w; }
		}
	}

	inline function set(row:Int, col:Int, v:Float) {
		switch (row) {
			case 0: switch (col) { case 0: vecs[0].x = v; case 1: vecs[1].x = v; case 2: vecs[2].x = v; case _: vecs[3].x = v; }; return;
			case 1: switch (col) { case 0: vecs[0].y = v; case 1: vecs[1].y = v; case 2: vecs[2].y = v; case _: vecs[3].y = v; }; return;
			case 2: switch (col) { case 0: vecs[0].z = v; case 1: vecs[1].z = v; case 2: vecs[2].z = v; case _: vecs[3].z = v; }; return;
			default: switch (col) { case 0: vecs[0].w = v; case 1: vecs[1].w = v; case 2: vecs[2].w = v; case _: vecs[3].w = v; }; return;
		}
	}

	public function multiply(other:BaseMatrix4x4):BaseMatrix4x4 {
		var a00 = vecs[0].x, a01 = vecs[1].x, a02 = vecs[2].x, a03 = vecs[3].x;
		var a10 = vecs[0].y, a11 = vecs[1].y, a12 = vecs[2].y, a13 = vecs[3].y;
		var a20 = vecs[0].z, a21 = vecs[1].z, a22 = vecs[2].z, a23 = vecs[3].z;
		var a30 = vecs[0].w, a31 = vecs[1].w, a32 = vecs[2].w, a33 = vecs[3].w;

		var b00 = other.vecs[0].x, b01 = other.vecs[1].x, b02 = other.vecs[2].x, b03 = other.vecs[3].x;
		var b10 = other.vecs[0].y, b11 = other.vecs[1].y, b12 = other.vecs[2].y, b13 = other.vecs[3].y;
		var b20 = other.vecs[0].z, b21 = other.vecs[1].z, b22 = other.vecs[2].z, b23 = other.vecs[3].z;
		var b30 = other.vecs[0].w, b31 = other.vecs[1].w, b32 = other.vecs[2].w, b33 = other.vecs[3].w;

		var c00 = a00 * b00 + a01 * b10 + a02 * b20 + a03 * b30;
		var c01 = a00 * b01 + a01 * b11 + a02 * b21 + a03 * b31;
		var c02 = a00 * b02 + a01 * b12 + a02 * b22 + a03 * b32;
		var c03 = a00 * b03 + a01 * b13 + a02 * b23 + a03 * b33;

		var c10 = a10 * b00 + a11 * b10 + a12 * b20 + a13 * b30;
		var c11 = a10 * b01 + a11 * b11 + a12 * b21 + a13 * b31;
		var c12 = a10 * b02 + a11 * b12 + a12 * b22 + a13 * b32;
		var c13 = a10 * b03 + a11 * b13 + a12 * b23 + a13 * b33;

		var c20 = a20 * b00 + a21 * b10 + a22 * b20 + a23 * b30;
		var c21 = a20 * b01 + a21 * b11 + a22 * b21 + a23 * b31;
		var c22 = a20 * b02 + a21 * b12 + a22 * b22 + a23 * b32;
		var c23 = a20 * b03 + a21 * b13 + a22 * b23 + a23 * b33;

		var c30 = a30 * b00 + a31 * b10 + a32 * b20 + a33 * b30;
		var c31 = a30 * b01 + a31 * b11 + a32 * b21 + a33 * b31;
		var c32 = a30 * b02 + a31 * b12 + a32 * b22 + a33 * b32;
		var c33 = a30 * b03 + a31 * b13 + a32 * b23 + a33 * b33;

		vecs[0].x = c00; vecs[0].y = c10; vecs[0].z = c20; vecs[0].w = c30;
		vecs[1].x = c01; vecs[1].y = c11; vecs[1].z = c21; vecs[1].w = c31;
		vecs[2].x = c02; vecs[2].y = c12; vecs[2].z = c22; vecs[2].w = c32;
		vecs[3].x = c03; vecs[3].y = c13; vecs[3].z = c23; vecs[3].w = c33;

		return this;
	}

	public function multiplied(other:BaseMatrix4x4):BaseMatrix4x4 {
		return this.clone().multiply(other);
	}

	public function transpose():BaseMatrix4x4 {
		var r = this.clone();
		r.vecs[0].y = this.vecs[1].x; r.vecs[0].z = this.vecs[2].x; r.vecs[0].w = this.vecs[3].x;
		r.vecs[1].x = this.vecs[0].y; r.vecs[1].z = this.vecs[2].y; r.vecs[1].w = this.vecs[3].y;
		r.vecs[2].x = this.vecs[0].z; r.vecs[2].y = this.vecs[1].z; r.vecs[2].w = this.vecs[3].z;
		r.vecs[3].x = this.vecs[0].w; r.vecs[3].y = this.vecs[1].w; r.vecs[3].z = this.vecs[2].w;
		return r;
	}

	public function determinant():Float {
		var m00 = vecs[0].x, m01 = vecs[1].x, m02 = vecs[2].x, m03 = vecs[3].x;
		var m10 = vecs[0].y, m11 = vecs[1].y, m12 = vecs[2].y, m13 = vecs[3].y;
		var m20 = vecs[0].z, m21 = vecs[1].z, m22 = vecs[2].z, m23 = vecs[3].z;
		var m30 = vecs[0].w, m31 = vecs[1].w, m32 = vecs[2].w, m33 = vecs[3].w;

		var det = 
			m03*m12*m21*m30 - m02*m13*m21*m30 - m03*m11*m22*m30 + m01*m13*m22*m30 +
			m02*m11*m23*m30 - m01*m12*m23*m30 - m03*m12*m20*m31 + m02*m13*m20*m31 +
			m03*m10*m22*m31 - m00*m13*m22*m31 - m02*m10*m23*m31 + m00*m12*m23*m31 +
			m03*m11*m20*m32 - m01*m13*m20*m32 - m03*m10*m21*m32 + m00*m13*m21*m32 +
			m01*m10*m23*m32 - m00*m11*m23*m32 - m02*m11*m20*m33 + m01*m12*m20*m33 +
			m02*m10*m21*m33 - m00*m12*m21*m33 - m01*m10*m22*m33 + m00*m11*m22*m33;

		return det;
	}

	public function invert():Null<BaseMatrix4x4> {
		var m = this;
		var a00 = m.vecs[0].x, a01 = m.vecs[1].x, a02 = m.vecs[2].x, a03 = m.vecs[3].x;
		var a10 = m.vecs[0].y, a11 = m.vecs[1].y, a12 = m.vecs[2].y, a13 = m.vecs[3].y;
		var a20 = m.vecs[0].z, a21 = m.vecs[1].z, a22 = m.vecs[2].z, a23 = m.vecs[3].z;
		var a30 = m.vecs[0].w, a31 = m.vecs[1].w, a32 = m.vecs[2].w, a33 = m.vecs[3].w;

		var b00 = a00*a11 - a01*a10;
		var b01 = a00*a12 - a02*a10;
		var b02 = a00*a13 - a03*a10;
		var b03 = a01*a12 - a02*a11;
		var b04 = a01*a13 - a03*a11;
		var b05 = a02*a13 - a03*a12;
		var b06 = a20*a31 - a21*a30;
		var b07 = a20*a32 - a22*a30;
		var b08 = a20*a33 - a23*a30;
		var b09 = a21*a32 - a22*a31;
		var b10 = a21*a33 - a23*a31;
		var b11 = a22*a33 - a23*a32;

		var det = b00 * b11 - b01 * b10 + b02 * b09 + b03 * b08 - b04 * b07 + b05 * b06;
		if (Math.abs(det) < 1e-12) return null;
		var invDet = 1.0 / det;

		var r00 = ( a11 * b11 - a12 * b10 + a13 * b09) * invDet;
		var r01 = (-a01 * b11 + a02 * b10 - a03 * b09) * invDet;
		var r02 = ( a31 * b05 - a32 * b04 + a33 * b03) * invDet;
		var r03 = (-a21 * b05 + a22 * b04 - a23 * b03) * invDet;

		var r10 = (-a10 * b11 + a12 * b08 - a13 * b07) * invDet;
		var r11 = ( a00 * b11 - a02 * b08 + a03 * b07) * invDet;
		var r12 = (-a30 * b05 + a32 * b02 - a33 * b01) * invDet;
		var r13 = ( a20 * b05 - a22 * b02 + a23 * b01) * invDet;

		var r20 = ( a10 * b10 - a11 * b08 + a13 * b06) * invDet;
		var r21 = (-a00 * b10 + a01 * b08 - a03 * b06) * invDet;
		var r22 = ( a30 * b04 - a31 * b02 + a33 * b00) * invDet;
		var r23 = (-a20 * b04 + a21 * b02 - a23 * b00) * invDet;

		var r30 = (-a10 * b09 + a11 * b07 - a12 * b06) * invDet;
		var r31 = ( a00 * b09 - a01 * b07 + a02 * b06) * invDet;
		var r32 = (-a30 * b03 + a31 * b01 - a32 * b00) * invDet;
		var r33 = ( a20 * b03 - a21 * b01 + a22 * b00) * invDet;

		vecs[0].x = r00; vecs[0].y = r10; vecs[0].z = r20; vecs[0].w = r30;
		vecs[1].x = r01; vecs[1].y = r11; vecs[1].z = r21; vecs[1].w = r31;
		vecs[2].x = r02; vecs[2].y = r12; vecs[2].z = r22; vecs[2].w = r32;
		vecs[3].x = r03; vecs[3].y = r13; vecs[3].z = r23; vecs[3].w = r33;

		return this;
	}

	public function transformVec4(v:Vector4):Vector4 {
		var x = v.x, y = v.y, z = v.z, w = v.w;
		return new Vector4(
			vecs[0].x * x + vecs[1].x * y + vecs[2].x * z + vecs[3].x * w,
			vecs[0].y * x + vecs[1].y * y + vecs[2].y * z + vecs[3].y * w,
			vecs[0].z * x + vecs[1].z * y + vecs[2].z * z + vecs[3].z * w,
			vecs[0].w * x + vecs[1].w * y + vecs[2].w * z + vecs[3].w * w
		);
	}

	public function transformVec3(v:Vector3):Vector3 {
		var x = v.x, y = v.y, z = v.z;
		var nx = vecs[0].x * x + vecs[1].x * y + vecs[2].x * z + vecs[3].x;
		var ny = vecs[0].y * x + vecs[1].y * y + vecs[2].y * z + vecs[3].y;
		var nz = vecs[0].z * x + vecs[1].z * y + vecs[2].z * z + vecs[3].z;
		return new Vector3(nx, ny, nz);
	}

	public function translate(move:Vector3):BaseMatrix4x4 {
		var t = new BaseMatrix4x4(1.0);
		t.vecs[3].x = move.x; t.vecs[3].y = move.y; t.vecs[3].z = move.z;
		return this.multiply(t);
	}

	public function scale(scale:Vector3):BaseMatrix4x4 {
		var s = new BaseMatrix4x4(1.0);
		s.vecs[0].x = scale.x; s.vecs[1].y = scale.y; s.vecs[2].z = scale.z;
		return this.multiply(s);
	}

	public function rotateX(angle:Float):BaseMatrix4x4 {
		var c = Math.cos(angle), s = Math.sin(angle);
		var r = new BaseMatrix4x4(1.0);
		r.vecs[1].y = c; r.vecs[1].z = -s;
		r.vecs[2].y = s; r.vecs[2].z = c;
		return this.multiply(r);
	}

	public function rotateY(angle:Float):BaseMatrix4x4 {
		var c = Math.cos(angle), s = Math.sin(angle);
		var r = new BaseMatrix4x4(1.0);
		r.vecs[0].x = c; r.vecs[0].z = s;
		r.vecs[2].x = -s; r.vecs[2].z = c;
		return this.multiply(r);
	}

	public function rotateZ(angle:Float):BaseMatrix4x4 {
		var c = Math.cos(angle), s = Math.sin(angle);
		var r = new BaseMatrix4x4(1.0);
		r.vecs[0].x = c; r.vecs[0].y = -s;
		r.vecs[1].x = s; r.vecs[1].y = c;
		return this.multiply(r);
	}

	public static function ortho(left:Float, right:Float, bottom:Float, top:Float, zNear:Float, zFar:Float):BaseMatrix4x4 {
		var out = new BaseMatrix4x4(1.0);
		out.vecs[0].x = 2.0 / (right - left);
		out.vecs[1].y = 2.0 / (top - bottom);
		out.vecs[2].z = -2.0 / (zFar - zNear);
		out.vecs[3].x = -(right + left) / (right - left);
		out.vecs[3].y = -(top + bottom) / (top - bottom);
		out.vecs[3].z = -(zFar + zNear) / (zFar - zNear);
		return out;
	}

	public static function perspective(fov:Float, aspect:Float, near:Float, far:Float):BaseMatrix4x4 {
		var f = 1.0 / Math.tan(fov * 0.5);
		var nf = 1.0 / (near - far);
		var out = new BaseMatrix4x4(0.0);
		out.vecs[0].x = f / aspect;
		out.vecs[1].y = f;
		out.vecs[2].z = (far + near) * nf;
		out.vecs[2].w = -1.0;
		out.vecs[3].z = (2.0 * far * near) * nf;
		return out;
	}

	public static function lookAt(eye:Vector3, center:Vector3, up:Vector3):BaseMatrix4x4 {
		var f = center.substract(eye).normalize();
		var s = f.cross(up.normalize()).normalize();
		var u = s.cross(f);

		var out = new BaseMatrix4x4(1.0);
		out.vecs[0].x = s.x; out.vecs[0].y = s.y; out.vecs[0].z = s.z; out.vecs[0].w = 0.0;
		out.vecs[1].x = u.x; out.vecs[1].y = u.y; out.vecs[1].z = u.z; out.vecs[1].w = 0.0;
		out.vecs[2].x = -f.x; out.vecs[2].y = -f.y; out.vecs[2].z = -f.z; out.vecs[2].w = 0.0;
		out.vecs[3].x = -s.dot(eye); out.vecs[3].y = -u.dot(eye); out.vecs[3].z = f.dot(eye); out.vecs[3].w = 1.0;
		return out;
	}

	#if cpp
	public function toStar():cpp.Star<cpp.Float32> {
		var ptr:RawPointer<cpp.Float32> = cast cpp.Native.nativeMalloc(16 * cpp.Native.sizeof(cpp.Float32));
		ptr[0] = vecs[0].x; ptr[1] = vecs[0].y; ptr[2] = vecs[0].z; ptr[3] = vecs[0].w;
		ptr[4] = vecs[1].x; ptr[5] = vecs[1].y; ptr[6] = vecs[1].z; ptr[7] = vecs[1].w;
		ptr[8] = vecs[2].x; ptr[9] = vecs[2].y; ptr[10] = vecs[2].z; ptr[11] = vecs[2].w;
		ptr[12] = vecs[3].x; ptr[13] = vecs[3].y; ptr[14] = vecs[3].z; ptr[15] = vecs[3].w;
		return untyped __cpp__("{0}", ptr);
	}
	#end

	public function toString():String {
		return 'mat4(\n  ${vecs[0]},\n  ${vecs[1]},\n  ${vecs[2]},\n  ${vecs[3]}\n)';
	}

	public function equals(other:BaseMatrix4x4, eps:Float = 1e-6):Bool {
		for (i in 0...4) {
			if (Math.abs(vecs[i].x - other.vecs[i].x) > eps) return false;
			if (Math.abs(vecs[i].y - other.vecs[i].y) > eps) return false;
			if (Math.abs(vecs[i].z - other.vecs[i].z) > eps) return false;
			if (Math.abs(vecs[i].w - other.vecs[i].w) > eps) return false;
		}
		return true;
	}
}
