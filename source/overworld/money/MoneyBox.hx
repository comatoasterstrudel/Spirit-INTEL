package overworld.money;

class MoneyBox extends FlxSpriteGroup
{
    public var box:CtSprite;

    public var numbers:Array<MoneyNumber> = [];

    public var targetMoney:Float = Money.money;

    public var offsetMap:Map<Int, Float> = [];
    public var textMap:Map<Int, String> = [];

    var up:Bool = true;

    public function new():Void{
        super();

        box = new CtSprite().createFromImage(Constants.moneyBoxBg);
        box.antialiasing = false;
        box.screenCenter();
        add(box);

        for(i in 0...10){
            var num = new MoneyNumber();
            num.ID = i;
            add(num);

            numbers.push(num);

            offsetMap.set(i, 0);
            textMap.set(i, "");
        }
    }

    override function update(elapsed):Void{
        adjustNumbers(elapsed);
        alignSprites();

        super.update(elapsed);
    }

    function adjustNumbers(elapsed:Float):Void{
        for(number in numbers){
            number.kill();
        }

        var letterArray = ["$"].concat(CtUtil.stringToArray(FlxStringUtil.formatMoney(targetMoney)));

        for(i in 0...letterArray.length){
            numbers[i].revive();
            numbers[i].text = letterArray[i];

            var bannedLetters:Array<String> = ["$", ".", ""];

            if(numbers[i].text != textMap.get(numbers[i].ID) && !bannedLetters.contains(textMap.get(numbers[i].ID)) && !bannedLetters.contains(numbers[i].text)){ // new text
                offsetMap.set(numbers[i].ID, up ? 10 : -10);
            }

            textMap.set(numbers[i].ID, numbers[i].text);

            numbers[i].offset.y = offsetMap.get(numbers[i].ID);

            offsetMap.set(i, CtUtil.lerpThing(offsetMap.get(numbers[i].ID), 0, elapsed, 4));

            if(numbers[i].text == "."){
                numbers[i].offset.x = -10;
            } else {
                numbers[i].offset.x = 0;
            }
        }
    }

    function alignSprites():Void{
        var aliveNumbers:Array<FlxSprite> = [];

        for(number in numbers){
            if(number.alive) aliveNumbers.push(number);
            number.alpha = box.alpha;
        }

        CtUtil.centerGroup(X, aliveNumbers, 10, box.x + box.width / 2, 30);
        for(number in aliveNumbers){
            CtUtil.centerSpriteOnSprite(number, box, false, true);
        }
    }

    public function playIntroAnimation():Void{
        box.alpha = 0;
        box.y -= 30;

        FlxTween.tween(box, {y: box.y + 30, alpha: 1}, 1, {ease: FlxEase.quartOut});
    }

    public function playOutroAnimation():Void{
        FlxTween.tween(box, {alpha: 0}, .5, {ease: FlxEase.quartOut});
    }

    public function tickMoney(?onComplete:Void->Void):Void{
        up = Money.money > targetMoney;
        FlxTween.tween(this, {targetMoney: Money.money}, 1 + (4 * (Math.abs(targetMoney - Money.money) / 100)), {onComplete: function(f):Void{
            if(onComplete != null) onComplete();
        }});
    }

    public function setMoney():Void{
        targetMoney = Money.money;
    }
}