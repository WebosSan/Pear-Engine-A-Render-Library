package pear.display;

import pear.core.Engine;
import pear.math.Matrix4x4;
import glad.Glad;
import haxe.ds.Vector;
import pear.utils.Color;
import pear.math.Vector4;
import pear.math.Vector2;
import pear.math.Vector3;
import pear.opengl.utils.VectorsData;
import pear.opengl.buffers.VAO;
import pear.opengl.buffers.EBO;
import pear.opengl.buffers.VBO;
import pear.opengl.Shader;

import pear.display.BitmapData;

class Bitmap {
    public var bitmapData:BitmapData;

    public var x:Float = 0;
    public var y:Float = 0;
    public var z:Float = 0;

    public var rotation:Vector3 = new Vector3();

    public var shader:Shader;
    
    private var _vao:VAO;
    private var _vbo:VBO;
    private var _ebo:EBO;

    public var color:Color = 0xFFFFFFFF;

    public var scale:Vector2  = new Vector2(1, 1);

    public function new(?bitmapData:BitmapData) {
        this.bitmapData = bitmapData ?? new BitmapData(100, 100);
        
        var vertex:VectorsData = [
            new Vector4(0, this.bitmapData.height, 0, 0),
            new Vector4(this.bitmapData.width, this.bitmapData.height, 1, 0),
            new Vector4(this.bitmapData.width, 0, 1, 1),
            new Vector4(0, 0, 0, 1) 
        ];

        shader = new Shader(ShaderDefaults.textureVertexShader, ShaderDefaults.textureFragmentShader);

        _vao = new VAO();
        _vao.activate();

        _vbo = new VBO(vertex);
        _vbo.activate();

        _ebo = new EBO([0, 1, 2, 2, 3, 0]);
        _ebo.activate();

        _vao.linkVBO(_vbo, 0, 4, 4 * 4, 0);      

        _vao.deactivate();
        _vbo.deactivate();
        _ebo.deactivate();
    }

    public function draw() {
        shader.activate();
        bitmapData.activate();

        shader.setVariable("image", 0);
        var m:Matrix4x4 = new Matrix4x4();
        m.translate(new Vector3(x, y, z));
        m.translate(new Vector3(bitmapData.width / 2, bitmapData.height / 2, 0));
        m.rotateX(rotation.x);
        m.rotateY(rotation.y);
        m.rotateZ(rotation.z);
        m.scale(new Vector3(scale.x, scale.y));
        m.translate(new Vector3(-bitmapData.width / 2, -bitmapData.height / 2, 0));
        shader.setVariable("model", m);
        shader.setVariable("spriteColor", Vector4.fromFArray(color.toFloatArray()));

        _vao.activate();
        Glad.drawElements(Glad.TRIANGLES, 6, Glad.UNSIGNED_INT, 0);
        
        _vao.deactivate();
        shader.deactivate();
        bitmapData.deactivate();
    }

    public function dispose() {
        _vao.dispose();
        _vbo.dispose();
        _ebo.dispose();
        shader.dispose();
        bitmapData.dispose();
    }
}