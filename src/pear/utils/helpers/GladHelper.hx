package pear.utils.helpers;

import glad.Glad;

@:cppFileCode('#include "vendor/include/glad/glad.h"')
class GladHelper {
	/**
	 * Buffers a float array to GPU (supports variable length)
	 */
	public static inline function bufferFloatArray(target:GlEnum, array:Array<cpp.Float32>, usage:GlEnum):Void {
		return untyped __cpp__("
        float* _cArray = new float[{0}->length];
        for (int i = 0; i < {0}->length; i++) {
            _cArray[i] = {0}->__get(i);
        }
        glBufferData({1}, {0}->length * sizeof(float), _cArray, {2});
        delete[] _cArray;
    ", array, target, usage);
	}

	/**
	 * Updates a sub-region of a float array buffer (supports variable length)
	 */
    /*
	public static inline function bufferSubFloatArray(target:GlEnum, offset:GlIntPointer, array:Array<cpp.Float32>):Void {
		return untyped __cpp__("
        float* _cArray = new float[{0}->length];
        for (int i = 0; i < {0}->length; i++) {
            _cArray[i] = {0}->__get(i);
        }
        glBufferSubData({1}, {2}, {0}->length * sizeof(float), _cArray);
        delete[] _cArray;
    ", array, target, offset);
	}
    */

	/**
	 * Buffers an int array to GPU (supports variable length)
	 */
	public static inline function bufferIntArray(target:GlEnum, array:Array<cpp.UInt32>, usage:GlEnum):Void {
		return untyped __cpp__("
        unsigned int* _cArray = new unsigned int[{0}->length];
        for (int i = 0; i < {0}->length; i++) {
            _cArray[i] = {0}->__get(i);
        }
        glBufferData({1}, {0}->length * sizeof(unsigned int), _cArray, {2});
        delete[] _cArray;
    ", array, target, usage);
	}

	/**
	 * Updates a sub-region of an int array buffer (supports variable length)
	 */
     /*
	public static inline function bufferSubIntArray(target:GlEnum, offset:GlIntPointer, array:Array<cpp.UInt32>):Void {
		return untyped __cpp__("
        unsigned int* _cArray = new unsigned int[{0}->length];
        for (int i = 0; i < {0}->length; i++) {
            _cArray[i] = {0}->__get(i);
        }
        glBufferSubData({1}, {2}, {0}->length * sizeof(unsigned int), _cArray);
        delete[] _cArray;
    ", array, target, offset);
	}
    */

	static inline function vertexFloatAttrib(varIndex:cpp.UInt32, size:Int, normalized:GlBool, stride:Int, offset:Int):Void {
		return untyped __cpp__("glVertexAttribPointer({0}, {1}, GL_FLOAT, {2}, {3} * sizeof(float), (void*)({4} * sizeof(float)))", varIndex, size,
			normalized, stride, offset);
	}
}
