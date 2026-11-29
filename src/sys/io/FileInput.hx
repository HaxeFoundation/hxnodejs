package sys.io;

import haxe.io.Bytes;
import haxe.io.Eof;
import haxe.io.Error;
import js.node.Buffer;
import js.node.Fs;

@:coreApi
class FileInput extends haxe.io.Input {
	var fd:Int;
	var pos:Int;

	var hasReachedEof = false;

	inline function throwEof():Void {
		hasReachedEof = true;
		throw new Eof();
	}

	@:allow(sys.io.File)
	function new(fd:Int) {
		this.fd = fd;
		pos = 0;
	}

	override public function readByte():Int {
		var buf = Buffer.alloc(1);
		readIntoBuffer(buf, 0, 1);
		return buf[0];
	}

	override public function readBytes(s:Bytes, pos:Int, len:Int):Int {
		var buf = Buffer.hxFromBytes(s);
		return readIntoBuffer(buf, pos, len);
	}

	function readIntoBuffer(buf:Buffer, bufPos:Int, len:Int):Int {
		var readed:Int = -1;
		try {
			readed = Fs.readSync(fd, buf, bufPos, len, this.readPosition());
		} catch (e:Dynamic) {
			if (e.code == "EOF")
				throw new Eof();
			else
				throw Error.Custom(e);
		}

		if (readed == 0) { // readSync returns 0 when reaches EOF
			throw new Eof();
		}

		this.advancePos(readed);

		return readed;
	}

	function readPosition():Null<Int> {
		return tell();
	}

	function advancePos(count:Int):Void {
		this.pos += count;
	}

	override public function close():Void {
		Fs.closeSync(fd);
	}

	public function seek(p:Int, pos:FileSeek):Void {
		hasReachedEof = false;
		switch (pos) {
			case SeekBegin:
				this.pos = p;
			case SeekEnd:
				this.pos = cast Fs.fstatSync(fd).size + p;
			case SeekCur:
				this.pos += p;
		}
	}

	public function tell():Int {
		return pos;
	}

	public function eof():Bool {
		return hasReachedEof;
	}
}
