package overworld.playermenu.pages.items;

class ItemTab extends FlxSpriteGroup
{
    public var item:String;
    public var data:ItemData;

    public var tabbg:CtSprite;

    var nameText:CtText;
    var quantityText:CtText;
    var smallIcon:CtSprite;

    var sprites:Array<FlxSprite> = [];
    var cropEffects:Array<UnitSelectorCrop> = [];

    var bg:CtSprite;

    public function new(item:String, bg:CtSprite):Void{
        super();

        this.item = item;
        this.data = cast Registry.get(ItemData, item);
        this.bg = bg;

        tabbg = new CtSprite().createColorBlock(320, 110, FlxColor.RED);
        tabbg.lerpManager.lerpY = true;
        tabbg.visible = false;
        add(tabbg);

        nameText = new CtText(0,0, data.name);
        nameText.setFormat(Constants.fontName, 45, FlxColor.BLACK);
        add(nameText);

        while(nameText.width > tabbg.width){
            nameText.scale.x -= 0.001;
            nameText.updateHitbox();
        }

        quantityText = new CtText(0,0, data.name);
        quantityText.setFormat(Constants.fontName, 45, FlxColor.GRAY);
        add(quantityText);

        if(data.smallIcon != ""){
            smallIcon = new CtSprite().createFromImage(Constants.itemSmallIconPath + data.smallIcon + ".png");
            smallIcon.antialiasing = false;
            add(smallIcon);
        }

        sprites = [nameText, quantityText];
        if(smallIcon != null) sprites.push(smallIcon);
        
        updatePositions();

        applyShaders(); 
    }

    override function update(elapsed:Float):Void{
        super.update(elapsed);

        updatePositions();
    }

    override function draw():Void{
        updateCropEffects();

        super.draw();
    }

    public function updatePositions():Void{
        tabbg.x = bg.x + 130;

        if(smallIcon != null){
            CtUtil.centerSpriteOnSprite(smallIcon, tabbg, false, true);
            smallIcon.x = tabbg.x - 60;
        }

        CtUtil.centerSpriteOnSprite(nameText, tabbg, false, true);
        nameText.x = tabbg.x;

        CtUtil.centerSpriteOnSprite(quantityText, tabbg, false, true);
        quantityText.x = tabbg.x + tabbg.width + 20;
    }

    public function adjustQuantity():Void{
        quantityText.text = "x" + Items.items.get(item);
    }

    function applyShaders():Void{
        var crop:Float = 70;

        for(sprite in sprites){
            var cropEffect = new UnitSelectorCrop(sprite, 0, FlxG.width, crop, FlxG.height - crop);
            sprite.shader = cropEffect;

            cropEffects.push(cropEffect);
        }
    }

    function updateCropEffects():Void{
        for(cropEffect in cropEffects) cropEffect.update();
    }
}