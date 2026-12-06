package overworld.money;

class MoneyNumber extends CtText
{
    public function new():Void{
        super(0,0,"2", Constants.fontName, 50, false);
        color = FlxColor.BLACK;
    }
}