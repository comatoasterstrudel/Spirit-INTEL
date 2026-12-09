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

        if(player.hitbox.velocity.x != 0 || player.hitbox.velocity.y != 0){
            frames.insert(0, {
                x: player.x + player.width / 2, 
                y: player.y + player.height, 
                facing: player.facing,
                animation: player.getDesiredMovementAnim(),
                frame: player.animation.curAnim.curFrame,
                animationLength: player.animation.curAnim.frames.length
            });

            for(i in 0...characters.length){
                var char:Character = characters[i];

                var frameNumber = Std.int(FlxMath.bound(getFrameNumByInt(i, elapsed), 0, frames.length - 1));
                var frame:FollowingPos = frames[frameNumber];

                if(frame == null) continue;

                var expectedPos = FlxPoint.get(frame.x - char.width / 2, frame.y - char.height);
                var curPos = FlxPoint.get(char.x, char.y);

                if(expectedPos.distanceTo(curPos) >= Constants.followingDistanceToCatchUp){ // catch up instead of teleporting
                    char.positionCharacter(CtUtil.lerpThing(char.x, frame.x - char.width / 2, elapsed, Constants.followingCatchUpSpeed), CtUtil.lerpThing(char.y, frame.y - char.height, elapsed, Constants.followingCatchUpSpeed));
                } else {
                    char.positionCharacter(frame.x - char.width / 2, frame.y - char.height);
                }

                char.facing = frame.facing;

                char.playAnimByNameWithPrefix(frame.animation);
                char.animation.curAnim.curFrame = frame.frame;
            }

            // trim additional unneeded frames
            var allowedFrames:Int = getFrameNumByInt(characters.length + 2, elapsed);

            if(frames.length > allowedFrames){
                frames.resize(allowedFrames);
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

    function getFrameNumByInt(i:Int, elapsed:Float):Int
    {
        return Std.int(Constants.followingFrameDelay * (i + 1) * (elapsed * 30));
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