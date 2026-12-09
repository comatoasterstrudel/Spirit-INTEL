package overworld.following;

class FollowingManager extends FlxBasic
{
    var characters:Array<Character> = [];
    var player:Character;

    var frames:Array<FollowingPos> = [];

    public function new(player:Character):Void{
        this.player = player;
        characters = [];

        super();
    }

    override function update(elapsed:Float):Void{
        super.update(elapsed);

        if(player.moving){
            frames.insert(0, {
                x: player.hitbox.x, 
                y: player.hitbox.y, 
                facing: player.facing,
                animation: player.getDesiredMovementAnim(),
                frame: player.animation.curAnim.curFrame,
                animationLength: player.animation.curAnim.frames.length
            });

            for(i in 0...characters.length){
                var char:Character = characters[i];

                var frame:FollowingPos = frames[Std.int(FlxMath.bound(Constants.followingFrameDelay * (i + 1), 0, frames.length - 1))];

                if(frame == null) continue;

                var expectedPos = FlxPoint.get(frame.x, frame.y);
                var curPos = FlxPoint.get(char.hitbox.x, char.hitbox.y);

                if(expectedPos.distanceTo(curPos) >= Constants.followingDistanceToCatchUp){ // catch up instead of teleporting
                    char.positionCharacterByHitbox(CtUtil.lerpThing(char.hitbox.x, frame.x, elapsed, Constants.followingCatchUpSpeed), CtUtil.lerpThing(char.hitbox.y, frame.y, elapsed, Constants.followingCatchUpSpeed));
                } else {
                    char.positionCharacterByHitbox(frame.x, frame.y);
                }

                char.facing = frame.facing;

                char.playAnimByNameWithPrefix(frame.animation);
                char.animation.curAnim.curFrame = frame.frame;
            }
        } else {
            for(i in 0...characters.length){
                var direction:String = switch (characters[i].facing)
                {
                    case LEFT: "left";
                    case RIGHT: "right";
                    case UP: "up";
                    case DOWN: "down";
                    default: "down";
                };

                characters[i].playAnimByNameWithPrefix("idle_" + direction);
            }
        }
    }

    public function addCharacter(chara:Character):Void{
        if(!characters.contains(chara)){
            characters.push(chara);

            chara.lockAnims = true;
            chara.noclip = true;
            chara.disableNPCMovement = true;
        }
    }

    public function removeCharacter(chara:Character, revertVars:Bool = true):Void{
        if(characters.contains(chara)){
            characters.remove(chara);

            if(revertVars){
                chara.lockAnims = false;
                chara.noclip = false;
                chara.disableNPCMovement = false;
            }
        }
    }

    public function hasCharacter(chara:Character):Bool
    {
        return characters.contains(chara);
    }

    override function destroy():Void{
        characters = null;
        player = null;
        frames = null;

        super.destroy();
    }
}