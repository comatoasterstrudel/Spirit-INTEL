package overworld.money;

class Money
{
    public static var money:Float = 0;

    public static function changeMoney(amount:Float):Void{
        money = FlxMath.roundDecimal(FlxMath.bound(money + amount, 0), 2);
    }   
}