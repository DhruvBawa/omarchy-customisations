# Spotlight menu shortcuts

I added ten [searchable commands](menus.patch) to Spotlight. Typing `install editors` takes me straight to Omarchy’s editor choices. Searching for `power options` opens the System menu, where I can choose what to do.

![Spotlight showing Omarchy menu shortcuts for the search term install](../../assets/screenshots/spotlight.png)

The other shortcuts open Install, Style, Services, Development, Terminals, Browsers, AI and Gaming. Each passes a fixed menu name to `omarchy menu summon`.

I also raised the card’s default opacity to 77.5%. In this version, the Python settings helper and QML agree on the default. A saved `cardOpacity` still takes precedence.

## Build and test

Run `./build.sh` on Omarchy with Git, jq, Node.js, Python 3 and Qt 6’s qmlformat. It fetches the [pinned version](upstream.json), applies the patch and validates the plugin. For an offline build, run `./build.sh "$HOME/.config/omarchy/plugins/io.github.maajix.spotlight"`.

The [search tests](test.cjs) use Spotlight’s ranking code and check each result against Omarchy’s installed menu definitions. They don’t run any commands. The build also runs Spotlight’s command and settings tests.

## Optional installation

Run `./install.sh` to copy the build into an unused plugin directory. It leaves existing plugins, keyboard shortcuts and shell settings alone.
