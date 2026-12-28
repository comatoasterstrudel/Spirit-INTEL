package texteffects.color;

class ColorEffect implements IEffect
{
    private var active:Bool;
    public function new(color:FlxColor)
    {
        this.color = new FlxColor(color);
        active = false;
    }

    public function reset(arg1:Int, arg2:Int, arg3:Int, nthCharacter:Int):Void
    {
        //
    }

    public function update(elapsed:Float):Void
    {
    }

    public function apply(text:Text):Void
    {
        text.color = color;
    }

    public function setActive(active:Bool):Void
    {
        this.active = active;
    }

    public function isActive():Bool
    {
        return active;
    }

    var color:FlxColor;
}