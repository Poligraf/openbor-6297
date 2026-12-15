OpenBOR 6297 (Pandory DX build, from DCurrent/openbor tag v6297 with the Pandory port)
=====================================================================================

WHAT IT IS
  OpenBOR is a beat-'em-up engine. It plays game packs ("paks") made by other people.
  This folder is the engine only. No game is included.

WHAT YOU MUST ADD YOURSELF
  Put your paks in:  <card>/pandory/openbor/Paks/
  (create the Paks folder if it is not there). The engine lists every .pak in it.
  Choose the game from the OpenBOR menu. Only use paks you have the right to play.

FIRST START
  Start "OpenBOR" from the front end (roms_pandory/scripts). The menu comes up. Do not switch
  the box off while the screen is changing.

CABINET CONTROLS (player 1 / player 2)
  Directions   arrows  /  PageUp PageDown Home End
  Buttons 1-6  A B C D E F  /  K L M N O P
  Start        1  /  2
  Select       I  /  9    (Escape: opens the menu, goes back, and leaves the game from the menu)
  Other keys:  F12 saves a screenshot (player 1)
  Players 3 and 4 use game controllers.
  NOT CHECKED ON THE CABINET YET: which keys choose and go back in the menus, and that Select leaves
  the game from the menu. The keys above are the ones the build maps; please tell us what happens.
  The volume knob is not followed by this launcher: the game's own volume is in its options menu.

FILES IT CREATES (in the openbor folder)
  openbor.log       the launcher's log (sound and exit code). Delete it any time.
  Saves/, Logs/, options and high scores written by the game. Delete them to reset.

LAUNCHER SWITCHES
  None yet. The launcher always writes openbor.log.

BUNDLED LIBRARIES (libs/)
  libvorbisfile, libvorbis, libogg (music), libvpx (WebM video), libpng16 (images).
  The device has SDL2 and zlib already; the launcher puts libs/ first on LD_LIBRARY_PATH.
  Their licences: see the projects' own sites (Xiph.org for Vorbis and Ogg, WebM for libvpx,
  libpng.org for libpng). Not included in this package yet.

LICENCE
  OpenBOR: see LICENSE.txt (the upstream licence, copied from the source tree).
  Built with the Linaro GCC 6.3.1 toolchain and the device's SDL 2.0.7.

NOT TESTED ON THE DEVICE YET
  This build has only started under qemu (no game). Sound, the picture, the controls and the
  menus must be checked on the cabinet. Send back openbor.log.
