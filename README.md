# X-Plane Key Sender
This plugin enables mapping keys in X-Plane 12 to be sent to a virtual or remote machine via TCP. The virtual/remote machine will need to run `xpkeylistener.py` which will receive and simulate a keyboard key being pressed and released. The specific key being pressed can be modified in the `xpkeysender.lua` plugin. The use case this plugin was developed for is macOS X-Plane 12 users that want to run [SayIntentions](https://www.sayintentions.ai) in a Windows VM and be able to map a key in X-Plane to be used with push-to-talk (PTT) in SayIntentions.

## Setup

#### General
- Obtain the IP address for your host and virtual machine.

#### Host (macOS)
- Install [FlyWithLua](https://forums.x-plane.org/files/file/82888-flywithlua-ng-next-generation-plus-edition-for-x-plane-12-win-lin-mac/) for X-Plane 12.
- Move `xpkeysender.lua` to the `X-Plane 12/Resources/plugins/FlyWithLua/Scripts` folder.
- Open `xpkeysender.lua` and update `local listener_ip = "192.168.64.2"` to the IP address of your virtual machine (Windows).

#### Virtual Machine (Windows)
- Follow installation instructions for [SayIntentionsForMac](https://github.com/paulfisher53/SayIntentionsForMac) except set `Network Mode` to `Shared Network` (default).
- Modify `run.bat` and update the IP address `10.0.0.2` to the IP address of your host (macOS) machine.
- Setup [SayIntentions](https://www.sayintentions.ai) to use the keyboard key specified in `xpkeysender.lua` for push-to-talk (PTT). The default key used is `n`, `m`, and `k` for key 1, key 2 and key 3 in the `xpkeysender.lua` plugin.
- Install [Python](https://www.python.org).
- Install the Python package pynput by using `pip install pynput` from Windows Powershell.

#### X-Plane
- Map a keyboard or controller binding to `FlyWithLua/xpkeysender/send_key1`, `FlyWithLua/xpkeysender/send_key2`, and `FlyWithLua/xpkeysender/send_key3`. By default, these will send the keys `n`, `m`, and `k` respectively.

## Using

1. Launch run.bat from [SayIntentionsForMac](https://github.com/paulfisher53/SayIntentionsForMac).
2. Launch xpkeylistener.py by double clicking or using `python .\xpkeylistener.py` from Windows Powershell.
3. Launch [SayIntentions](https://www.sayintentions.ai).
4. Launch X-Plane 12.