import js.node.Assert;
import sys.FileSystem;
import sys.io.File;

class FileWritingAndReading {
	static function main() {
		testTemplateSaveAndGetContent(File.saveContent, File.getContent, "File.saveContent == File.getContent");
		testTemplateSaveAndGetContent(doFileWrite, doFileRead, "File.write == File.read");
	}

	// ----------------------------------------------------------

	static function doFileWrite(filename:String, content:String) {
		var output = File.write(filename);
		output.writeString(content);
		output.close();
	}

	static function doFileRead(filename):String {
		var buffer = new StringBuf();
		var input = File.read(filename);
		try {
			while (!input.eof()) {
				var b = input.readByte();
				buffer.addChar(b);
			}
		} catch (Eof) {};

		input.close();

		return buffer.toString();
	}

	//-----------------------------------------------------------

	static function testTemplateSaveAndGetContent(doSave:(String, String) -> Void, loadContent:(String) -> String, msg:String) {
		var content = randomString();
		var filename = randomString(10, false) + ".txt";

		trace('[${msg}]: Saving...');
		doSave(filename, content);
		trace('[${msg}]: Reading...');
		var readedContent = loadContent(filename);

		try {
			Assert.equal(readedContent, content, msg);
			trace('[${msg}]: Readed with success');
		} catch (e) {
			trace('failed with filename (${filename}) and content: ${content}');
			FileSystem.deleteFile(filename);
			throw e;
		}

		FileSystem.deleteFile(filename);
	}

	static function randomString(?length:Int = null, useSpace:Bool = true):String {
		var chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789" + (useSpace ? " " : "");
		var lenString:Int = length == null ? randInt(100) + 1 : length;

		var s = new StringBuf();
		for (i in 0...lenString) {
			var idx = randInt(chars.length);
			s.addChar(chars.charCodeAt(idx));
		}

		return s.toString();
	}

	static function randInt(maxNum:Int):Int {
		return Std.int(Math.random() * maxNum);
	}
}
