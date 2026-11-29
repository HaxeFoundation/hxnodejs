import haxe.io.Eof;

class SimpleEcho {
	static function main() {
		var stdin = Sys.stdin();

		try {
			var line:String = null;
			Sys.print("$ ");
			while ((line = stdin.readLine()) != null) {
				Sys.println(line);
				Sys.print("$ ");
			}
		} catch (e:Eof) {
			Sys.println('Got EOF. Finished');
		}
	}
}
