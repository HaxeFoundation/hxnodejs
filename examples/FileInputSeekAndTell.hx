import js.node.Assert;
import sys.FileSystem;
import sys.io.File;
import sys.io.FileInput;

class FileInputSeekAndTell {
	static function main() {
		new FileInputSeekAndTell().run();
	}

	var content:String;
	var path:String;
	var input:FileInput;

	public function new() {
		this.content = "Lorem ipsum dolor sit amet";
		this.path = "out.txt";
	}

	public function run() {
		File.saveContent(path, content);

		try {
			input = File.read(path);
			doTests();
		} catch (e) {
			cleanup();
			throw e;
		}

		cleanup();
	}

	function doTests() {
		tellShouldBe(0, "At start");

		input.readByte();
		tellShouldBe(1, "After reading 1 byte");

		input.readAll();
		tellShouldBe(content.length, "After reading all");

		input.seek(-1, SeekEnd);
		tellShouldBe(content.length - 1, "SeekEnd - 1");

		var pos = randInt(content.length);
		input.seek(pos, SeekBegin);
		tellShouldBe(pos, 'Seek to ${pos}');

		input.seek(1, SeekCur);
		tellShouldBe(pos + 1, 'SeekCur + 1');

		input.seek(-1, SeekCur);
		tellShouldBe(pos, 'SeekCur - 1');
	}

	function cleanup() {
		if (input != null) {
			input.close();
			input = null;
		}

		FileSystem.deleteFile(path);
	}

	function tellShouldBe(expected:Int, ?msg:String = null) {
		Assert.equal(input.tell(), expected, msg);

		trace('${msg}, tell: ${input.tell()}');
	}

	static function randInt(maxNum:Int):Int {
		return Std.int(Math.random() * maxNum);
	}
}
