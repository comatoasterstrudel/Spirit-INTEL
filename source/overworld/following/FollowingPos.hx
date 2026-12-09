package overworld.following;

typedef FollowingPos = {
    var x:Float;
    var y:Float;
    var facing:FlxDirectionFlags;
    var animation:String;
    var frame:Int; // this only gets used if theres the same amount of frames in the anim
    var animationLength:Int;
}