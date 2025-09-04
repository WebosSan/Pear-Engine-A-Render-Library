package pear.opengl.buffers;

import glad.Glad.GlUInt;

/**
 * I dont fucking why i made a interface for buffer objects
 */
interface IBO {
    public var id:GlUInt;

    public function activate():Void;
    public function deactivate():Void;
    public function dispose():Void;
}