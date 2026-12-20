package battle.ui.bottombar;

class SmallerIcon extends FlxSpriteGroup
{
    /**
	 * The background sprite to go behind the other sprites.
	 */
	public var bgSprite:CtSprite;

    public var realSprite:CtSprite;

	/**
	 * The outline to be shown above the other sprites
	 */
    public var outlineSprite:CtSprite;

    var type:SmallerIconType;

    public var allowed:Bool = false;

    public function new(x:Float, y:Float, type:SmallerIconType):Void{
        this.type = type;

        super();

        bgSprite = new CtSprite(x, y, false).createFromImage(Constants.smallBoxBgGraphicPath);
		bgSprite.antialiasing = false;
		add(bgSprite);

        var iconGraphic:String;

        switch(type){
            case MOVE:
                iconGraphic = "move";
            case ITEM:
                iconGraphic = "item";
        }

		realSprite = new CtSprite(x, y, false).createFromImage(Constants.smallBoxImgGraphicPath + iconGraphic + ".png");
        realSprite.antialiasing = false;
        add(realSprite);
        
		outlineSprite = new CtSprite(x, y, false).createFromImage(Constants.smallBoxOutlineGraphicPath);
        outlineSprite.antialiasing = false;
        add(outlineSprite); 

        updateBox();
    }

    public function updateBox():Void{
        switch(type){
            case MOVE:
                allowed = Save.allowMovement && !PlayState.movedThisTurn;
            case ITEM:
                allowed = Save.allowItems && PlayState.checkItemValidity();
        }

        if(allowed){
            realSprite.revive();

            for(spr in [outlineSprite, bgSprite, realSprite]){
                spr.color = FlxColor.WHITE;
            }
        } else {
            realSprite.kill();

            for(spr in [outlineSprite, bgSprite, realSprite]){
                spr.color = FlxColor.GRAY;
            }
        }

        CtUtil.centerSpriteOnSprite(realSprite, outlineSprite, true, true);
    }
}