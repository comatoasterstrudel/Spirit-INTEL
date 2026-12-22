package config;

class ConfigRightText extends CtText
{
    var option:Option;
    var leftText:CtText;
    var bg:CtSprite;

    public function new(option:Option, leftText:CtText, bg:CtSprite):Void{
        super(bg.x + 400,0,"Placeholder Heh");
        
        this.option = option;
        this.leftText = leftText;
        this.bg = bg;

        setFormat(Constants.fontName, 50, FlxColor.BLACK);
    }

    public function updateText():Void{
        switch(option.type){
            case BOOL:
                var result = Config.checkBoolOption(option.base.id);

                text = result ? "Enabled" : "Disabled";
            case INT:
                var result = Config.checkIntOption(option.base.id);

                text = Std.string(result);
            case STRING:
                var result = Config.checkStringOption(option.base.id);

                text = result;
        }

        scale.set(1,1);
        updateHitbox();

        var maxWidth:Int = 350;

        while(width >= maxWidth){
            scale.x -= 0.001;
            updateHitbox();
        }

        setPosition(bg.x + Constants.configMenuMiddlePos - width / 2, leftText.y);
    }
}