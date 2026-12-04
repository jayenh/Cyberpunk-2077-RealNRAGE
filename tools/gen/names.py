# Name data for RealNRAGE. Written for this mod. Append-only per list once shipped (saves store indices).
L = lambda s: [x.strip() for x in s.split("|") if x.strip()]

F = {}

# Tyger Claws: the first 32 nicks and 24 families are the shipped legacy lists, unchanged and in order.
F["TygerClaws"] = dict(
 male=L("Kenji|Hiroshi|Daisuke|Ren|Sora|Takeshi|Haruto|Kaito|Ryo|Akira|Shun|Yuto|Daiki|Kazuki|Sho|Tatsuya|Makoto|Isamu|Jun|Kenta|Naoki|Satoshi|Tomo|Yusuke|Masaru"),
 female=L("Yuki|Mei|Aiko|Nao|Emi|Saki|Rina|Haruka|Yui|Kana|Misaki|Ayaka|Miyu|Hina|Asuka|Natsumi|Reiko|Sayuri|Momo|Chiharu|Kaede|Rei|Noriko|Tomoko|Erika"),
 family=L("Mori|Tanaka|Sato|Kobayashi|Watanabe|Ito|Yamada|Nakamura|Hayashi|Shimizu|Kato|Ishikawa|Ogawa|Fujita|Matsuda|Endo|Aoki|Sakai|Kondo|Murata|Kimura|Inoue|Hasegawa|Okada"
   "|Nishimura|Kikuchi|Miyazaki|Hirano|Sugimoto|Kubo|Arai|Ueda|Takeda|Nomura"),
 nick=L("Razorwire|Paper Tiger|Katana Ken|Neon Fang|Static|Glitch|Overclock|Lantern|Two-Stroke|Chopstick|Ghost Ink|Redline|Koi|Hollowpoint|Sake Bomb|Silk|Monowire|Pachinko|Tin Can|Hairline|Firecracker|Busted Halo|Lucky Seven|Smoke|Throttle|Ink Blot|Whisper|Chrome Lily|Bonsai|Kickstand|Afterburn|Copperhead"
   "|Origami|Red Oni|Paper Lantern|Wasabi|Shuriken|Snapdragon|Karaoke|Neon Koi|Bad Omen|Shiv|Tatami|Jade Tooth|Blackout|Cherry Bomb|Gearhead|Sideswipe|Torque|Two Tails|Kitsune|Nightcap|Slipstream|Hotwire|Daruma|Rice Burner|Tiger Balm|Velvet|Fuse|Long Shadow"),
)

F["Maelstrom"] = dict(
 male=L("Dmitri|Viggo|Rusty|Garrett|Ivo|Brann|Silas|Kurtz|Teodor|Wade|Nils|Ozzy|Reinhold|Damon|Lukas|Grigor|Cal|Boris|Emmett|Stellan|Ward|Jarek|Thane|Milo|Gus"),
 female=L("Nadia|Katya|Lex|Rhea|Tamsin|Vera|Ilse|Dagny|Roxanne|Mara|Sasha|Petra|Wren|Odile|Greta|Juno|Zora|Hex|Ines|Lyra|Brigid|Elke|Nova|Tess|Yelena"),
 family=L("Kowalski|Varga|Sokol|Brandt|Novak|Hale|Mercer|Dvorak|Rask|Kessler|Horvat|Stahl|Grimes|Volkov|Draper|Lindqvist|Zeller|Marek|Crane|Okonkwo|Becker|Grant|Vance|Holt|Ruhl"),
 nick=L("Scrapjaw|Optic|Ten-Eyes|Hacksaw|Diode|Gearbox|Shrapnel|Coldsore|Bytebite|Lockjaw|Rivet|Sprocket|Static Choir|Burnout|Wirehead|Ferrous|Grinder|Red Lens|Junkyard|Solder|Overvolt|Crankcase|Stripmine|Gash|Piston|Mangler|Socket|Rustbelt|Feedback|Chrome Dome|Splice|Slagheap|Torchlight|Ironmonger|Coil|Bolt Cutter|Throttlebone|Nullbyte|Spark Plug|Shredder|Carburetor|Crowbar|Pigiron|Antenna|Krank|Hiss|Wreckage|Blowtorch|Meltdown|Glass Eye"),
)

F["Valentinos"] = dict(
 male=L("Mateo|Diego|Alejandro|Rafael|Javier|Emilio|Santiago|Luis|Andres|Tomas|Hector|Ricardo|Joaquin|Esteban|Ramon|Marco|Gabriel|Felix|Raul|Cristian|Arturo|Ignacio|Benito|Octavio|Julian"),
 female=L("Lucia|Valeria|Camila|Sofia|Ximena|Paloma|Rosa|Marisol|Inés|Daniela|Gabriela|Elena|Alma|Pilar|Catalina|Yolanda|Renata|Beatriz|Lupe|Adriana|Carmen|Mariana|Isabel|Graciela|Luz"),
 family=L("Herrera|Castillo|Ramirez|Morales|Vega|Ortega|Delgado|Navarro|Salazar|Fuentes|Guerrero|Rojas|Cortez|Mendoza|Rios|Paredes|Ibarra|Aguilar|Solis|Cardenas|Villanueva|Espinoza|Montoya|Zamora|Luna"),
 nick=L("Santo|Cuervo|Chispa|Lobo|Gato|Relámpago|Dulce|Calavera|Rey|Flaco|Gordo|Chuy|Tigre|Primo|Mariposa|Oro|Bala|Diablito|Cielo|Corazón|Huesos|Nene|Chato|Fuego|Sombra|Plata|Rosario|Toro|Guapo|Brujo|Vela|Cuchillo|Pirata|Milagro|Chulo|Ángel|Charro|Mosca|Tormenta|Loco|Canela|Cruz|Paloma Negra|Serpiente|Jefe|Chacal|Chiquita|Lucero|Sangre|Dientes"),
)

F["SixthStreet"] = dict(
 male=L("Travis|Cody|Dale|Brent|Hank|Wyatt|Jesse|Clint|Mason|Rhett|Duane|Kyle|Grady|Boone|Colt|Earl|Randy|Troy|Buck|Lyle|Ty|Dwight|Garth|Hollis|Shane"),
 female=L("Tammy|Shelby|Darla|Kayleigh|Jolene|Crystal|Brandi|Dakota|Reba|Kristen|Savannah|Lacey|Tara|Courtney|Misty-Lynn|Bobbie|Dixie|Laurel|Josie|Harper|Mandy|Raylene|Wanda|Kelsey|Paige"),
 family=L("Walker|Barnes|McCoy|Tucker|Hatfield|Pruitt|Dawson|Garrett|Colby|Boyd|Hollister|Rawlins|Coleman|Briggs|Mabry|Cutler|Haskins|Pickett|Dunham|Slade|Kincaid|Royal|Whitlock|Starnes|Fenton"),
 nick=L("Sarge|Patriot|Dog Tag|Tripwire|Bulldog|Stars|Stripes|Gunny|Deadeye|Bootcamp|Iron Eagle|Flatbed|Hardtack|Buckshot|Frontier|Rebel|Lone Star|Shotgun|Muster|Ranger|Ammo Can|Picket|Sentry|Doughboy|Marshal|Bunker|Liberty|Minuteman|Old Glory|Ricochet|Claymore|Trench|Grunt|Cadence|Dixie Cup|Hellfire|Point Man|Tracer|Recon|Bayonet|Halfback|Overwatch|Charlie|Highway|Pickup|Ironside|Redneck Rose|Flagpole|Hometown|Fireteam"),
)

F["Animals"] = dict(
 male=L("Brock|Tank|Duke|Moose|Bruno|Dax|Rocco|Hugo|Bram|Kane|Titus|Jax|Remy|Otis|Gunther|Thor|Ivan|Zeke|Bo|Rex|Magnus|Dutch|Leon|Ajax|Sten"),
 female=L("Bianca|Raven|Steel|Kira|Freya|Jett|Valka|Roxie|Tamara|Sloane|Blaze|Hilde|Inga|Dominika|Ronja|Thea|Skye|Ursa|Brenna|Cass|Leni|Mila|Jade|Tova|Runa"),
 family=L("Strand|Krueger|Bauer|Haugen|Rourke|Mason|Drago|Kovacs|Steele|Hartmann|Rudd|Brennan|Moller|Gage|Larkin|Volk|Brandvold|Hess|Kruger|Rydell|Nash|Torvik|Mancini|Barlow|Grove"),
 nick=L("Rhino|Silverback|Bison|Grizzly|Mastiff|Jaws|Bonecrusher|Tusk|Gorilla|Brick Wall|Hammerhand|Knuckles|Ox|Wolverine|Hyena|Boar|Rottweiler|Juggernaut|Steamroller|Big Cat|Musclehead|Crusher|Mammoth|Hippo|Komodo|Bear Trap|Pitbull|Rampage|Hulking|Neckbreaker|Bloodhound|Bighorn|Warthog|Kodiak|Mongoose|Snapjaw|Wild Dog|Stampede|Thunderfist|Gut Punch|Iron Lung|Brawler|Feral|Howler|Sledge|Lumberjack|Clubber|Diesel|Jackal|Cerberus"),
)

F["VoodooBoys"] = dict(
 male=L("Jean-Baptiste|Wilfrid|Emmanuel|Jacques|Lucien|Toussaint|Pierre|Fritz|Marcel|Rodney|Dieuseul|Frantz|Ludovic|Henri|Wesner|Claude|Anselme|Josué|Michelet|Rony|Fabrice|Stanley|Gérard|Yves|Kervens"),
 female=L("Marie-Claire|Nadège|Fabiola|Guerline|Rose-Marie|Mirlande|Esther|Sabine|Mireille|Josiane|Lourdes|Fifi|Claudette|Évelyne|Ketty|Nathalie|Roseline|Bénédicte|Adeline|Guerda|Dieula|Martine|Yveline|Solange|Anaïse"),
 family=L("Joseph|Baptiste|Pierre-Louis|Jean-Charles|Dorvil|Saint-Fleur|Augustin|Delva|Celestin|Lafortune|Desir|Belizaire|Toussaint|Bastien|Moise|Noel|Charlemagne|Polynice|Leblanc|Fils-Aimé|Dorsainvil|Estimé|Jeune|Valcourt|Mathurin"),
 nick=L("Loa|Gede|Crossroads|Mambo|Bones|Static Spirit|Ghost Signal|Midnight|Cemetery|Sabbath|Zombi|Candle|Rum|Machete|Drum|Veve|Rooster|Rainmaker|Bokor|Hex Key|Silent Code|Moonless|Ashes|Root|Gris-Gris|Blackwater|Charm|Shade|Pitch|Hollow|Smoke Prayer|Coffin|Lwa|Dark Net|Daemon|Whisperer|Feedback Spirit|Lantern Eye|Swamp|Echo|Requiem|Marrow|Calabash|Barrel|Snake Eye|Grave Dirt|Daybreak|Kite|Crow|Raindrum"),
)

F["Scavengers"] = dict(
 male=L("Oleg|Anatoly|Pyotr|Sergei|Vadim|Yuri|Maksim|Kostya|Gennady|Arkady|Ruslan|Stepan|Lev|Timur|Fyodor|Valery|Igor|Egor|Zakhar|Matvei|Dima|Bogdan|Kirill|Semyon|Roman"),
 female=L("Olga|Irina|Svetlana|Lyudmila|Daria|Polina|Galina|Oksana|Alina|Tatiana|Larisa|Zhanna|Vika|Masha|Inna|Alla|Lera|Nina|Raisa|Ksenia|Anfisa|Sonya|Yulia|Zoya|Varvara"),
 family=L("Petrov|Sidorov|Morozov|Lebedev|Kozlov|Orlov|Zaitsev|Belov|Gusev|Titov|Frolov|Komarov|Krylov|Baranov|Tarasov|Zhukov|Rybakov|Sorokin|Medvedev|Gromov|Antonov|Bykov|Shubin|Lazarev|Naumov"),
 nick=L("Butcher|Scalpel|Ripper|Tagger|Chop Shop|Ice Bath|Coldbox|Harvest|Bonesaw|Gutter|Leech|Vulture|Kidney|Cleaver|Jackknife|Meat Hook|Organ|Rag|Stitch|Bleach|Sawbones|Rat King|Grub|Crowbar Kolya|Scrap|Bucket|Tarp|Mortician|Sickle|Hacksaw Olga|Fishhook|Bagman|Graverobber|Plunder|Carrion|Gravel|Tick|Cutter|Freezer|Bodybag|Lockpick|Nightshift|Morgue|Ghoul|Shovel|Weasel|Chisel|Marrowbone|Scalper|Hagfish"),
)

F["TheMox"] = dict(
 male=L("Felix|Rio|Jules|Ash|Indigo|Dorian|Kit|Ezra|Lark|Rowan|Sasha-Ray|Theo|Quinn|Basil|Remy|Corin|Ellis|Phoenix|Zane|Sunny|Milo|Oren|Robin|Cass|Emery"),
 female=L("Roxy|Lola|Tinsel|Candy|Venus|Kiki|Zelda|Opal|Ruby|Glitter|Pixie|Starla|Bambi|Daisy|Jinx|Fifi-Rae|Coco|Lulu|Trixie|Marigold|Bunny|Dolly|Electra|Sapphire|Velour"),
 family=L("Lane|Monroe|Delacroix|Vale|Sterling|Rivers|Blaise|Fontaine|Kingsley|Marlowe|Devereaux|Wilde|Hart|Rossi|Calloway|Snow|Lavigne|Chase|Belmont|Ashby|Starr|Cruz|Faye|Navarre|Bellamy"),
 nick=L("Lipstick|Spike Heel|Brass Knuckle|Velvet Fist|Riot Grrl|Mascara|Hairpin|Neon Kiss|Switchblade|Pink Slip|Sugar|Bubblegum|Garter|Rhinestone|Fishnet|Glitterbomb|Cat Scratch|Bad Kitty|Mirrorball|Feather Boa|Safety Pin|Sequin|Hot Rod|Cupcake|Disco|Lace|Cherry|Stiletto|Mouthguard|Punchline|Rouge|Snapback|Blacklight|Lollipop|Sweetheart|Heartbreaker|Showstopper|Thunderthighs|Doll Face|Firecracker Fay|Rose Thorn|Brawlbunny|Lucky Strike|Tease|Mischief|Bandit|Shimmer|Kitty Claw|Velvet Rope|Encore"),
)

F["Wraiths"] = dict(
 male=L("Cade|Rourke|Dusty|Hollis|Jedediah|Crane|Lyle|Rafe|Trace|Wes|Booker|Jethro|Cyrus|Ike|Abel|Roan|Silas|Gideon|Zeb|Tobias|Luther|Amos|Hayes|Ridge|Vic"),
 female=L("Rae|Dusty-Ann|Hattie|Sage|Della|Jessa|Lark|Tilly|Nell|Mercy|Wynn|Cora|Prudence|Ivy|Echo|Faye|Hester|Willa|Sunday|Josephine|Clem|Augusta|Birdie|Opal|Shiloh"),
 family=L("Dunmore|Calder|Rook|Hatch|Varner|Bishop|Crow|Saddler|Ketchum|Graves|Dillard|Mott|Pike|Rennick|Ashby|Burkett|Coyle|Slocum|Thorne|Vickers|Wilder|Yarrow|Harlan|Bray|Lusk"),
 nick=L("Dust Devil|Sandstorm|Mirage|Bleached|Hollow|Gravedigger|Buzzard|Rattlesnake|Scorpion|Dry Gulch|Tumbleweed|Sun Dog|Ghost Rider|Skull Rack|Spurs|Heat Haze|Bonedry|Coyote|Rustwater|Badlands|Hitch|Sidewinder Jack|Saltflat|Blister|Wraithfire|Dead Mile|Exhaust|Desert Rose|Grit|Mesa|Arroyo|Dustbowl|Thirst|Carrion Crow|Black Sun|Chainlink|Tire Iron|Dune|Highwayman|Roadkill|Ghost Town|Sunstroke|Barbed Wire|Dry Bones|Smokestack|Wasteland|Jackrabbit|Stray|Sandpaper|Vulture Queen"),
)

F["Barghest"] = dict(
 male=L("Anders|Callum|Rashid|Mikkel|Darius|Oskar|Kian|Tariq|Stefan|Ronan|Emre|Henrik|Kofi|Bastian|Yusuf|Ivo|Declan|Mehmet|Sven|Arash|Jonas|Kamil|Piet|Ewan|Dragan"),
 female=L("Leila|Signe|Ayesha|Malin|Zainab|Freja|Noor|Katrin|Amira|Ingrid|Dalia|Siobhan|Yasmin|Astrid|Mina|Fatima|Karin|Rasa|Sana|Hedda|Laleh|Agnes|Tuva|Elif|Mirela"),
 family=L("Holm|Rahimi|Brennan|Lindgren|Kaya|Okafor|Dahl|Haddad|Novak|Sorensen|Yilmaz|McAllister|Ivanovic|Bergstrom|Farouk|Kerr|Demir|Aalto|Mansour|Pavlovic|Quinlan|Nyberg|Abara|Hakimi|Rask"),
 nick=L("Warden|Bulwark|Checkpoint|Iron Sights|Sergeant Major|Flak|Mortar|Paladin|Halberd|Garrison|Sapper|Breacher|Overlord|Watchdog|Siege|Bastion|Rampart|Rook|Spearhead|Vanguard|Sniper Six|Hammer Two|Cordon|Lockdown|Grenadier|Shellshock|Firebase|Flashbang|Ironclad|Tripod|Outrider|Badger|Hound|Trigger|Phalanx|Centurion|Gatekeeper|Sentinel|Field Marshal|Drill|Frag|Muzzle|Sling|Slate|Black Dog|Watchman|Iron Wolf|Redcap|Bayonet Six|Cinder"),
)

F["Arasaka"] = dict(
 male=L("Hideo|Tetsuya|Masato|Ryota|Kazuhiro|Shinji|Yoshiro|Takumi|Nobuo|Atsushi|Hayato|Kenichi|Sotaro|Michio|Teruo|Koji|Fumio|Ryosuke|Haruki|Yoshiaki|Genji|Kunio|Shigeru|Itsuki|Minoru"),
 female=L("Ayame|Chie|Fumiko|Harumi|Izumi|Junko|Kyoko|Mariko|Megumi|Nanami|Rumi|Sachiko|Shiori|Tamaki|Yoko|Akane|Eri|Hitomi|Kumiko|Midori|Nozomi|Sumire|Wakana|Yoshie|Ran"),
 family=L("Shirogane|Kurosawa|Ishida|Kanemoto|Hoshino|Minami|Sakamoto|Tachibana|Ichikawa|Sugiyama|Onishi|Kawaguchi|Morita|Yoshida|Kuroda|Hamada|Shibata|Matsumoto|Kanda|Ota|Iwasaki|Nagai|Takagi|Mochizuki|Uchida"),
 nick=L("Ronin|Shadow Unit|Kage|Silent Blade|Iron Lotus|Black Crane|Cold Steel|Executive|Gatekeeper|Ghost Protocol|Blue Ice|Clean Slate|Last Light|Obsidian|Mirror|Quiet Storm|Snowfall|Tsunami|Zero Day|Paper Crane|White Noise|Honor Guard|Firewall|Black Glass|Red Seal|Steel Petal|Silver Fox|Overseer|Nightingale|Watcher|Sharp Edge|Proxy|Cipher|Asset|Sanction|Fixer Killer|Tidewater|Tenebrous|Ink Brush|Long Knife|Moonblade|Stone Garden|Jade Mask|Glass Wall|Hollow Sword|Pale Hand|Cleaner|Signal|Quiet Hour|Final Notice"),
)

F["Militech"] = dict(
 male=L("Bradley|Connor|Grant|Pierce|Reid|Spencer|Trent|Wade|Bryce|Colton|Dalton|Hunter|Logan|Nolan|Preston|Russell|Tanner|Blake|Carter|Derek|Garrison|Jared|Keith|Lance|Mitchell"),
 female=L("Alexis|Brooke|Danielle|Erin|Jordan|Kendra|Lauren|Megan|Morgan|Natalie|Rachel|Shannon|Taylor|Whitney|Allison|Brianna|Casey|Devon|Jillian|Kristin|Leslie|Monica|Robin|Stacy|Vanessa"),
 family=L("Harding|Caldwell|Whitaker|Brooks|Langley|Mercer|Sutton|Calloway|Prescott|Holloway|Ashford|Benning|Lockhart|Stratton|Wexler|Dunbar|Kensington|Radford|Talbot|Fairchild|Garland|Hawthorne|Maddox|Pendleton|Vaughn"),
 nick=L("Overkill|Ironclad|Spec Op|Hardpoint|Payload|Airstrike|Killswitch|Night Hawk|Tomahawk|Warhead|Contract|Liability|Collateral|Endgame|Hellcat|Viper|Warthog|Apex|Kingpin|Blackjack|Longbow|Thunderbolt|Patriot Arms|Sabre|Raptor|Falcon|Hammerhead|Ironhide|Specter|Valkyrie|Mustang|Zulu|Bravo Six|Gunship|Recall|Ground Zero|Brass|Dog Soldier|Steel Rain|Crossfire|Wolfpack|Ironfist|Guardian|Saber Six|Kill Order|Spartan|Lancer|Reaper|Outrunner|Paygrade"),
)

F["NCPD"] = dict(
 male=L("Frank|Tom|Mike|Rick|Joe|Danny|Ed|Kevin|Pete|Sam|Bill|Ray|Steve|Marcus|Tony|Vince|Phil|Greg|Andre|Carl|Lou|Nate|Dennis|Owen|Hal"),
 female=L("Linda|Kate|Maria|Angela|Denise|Sharon|Teresa|Michelle|Lisa|Sandra|Donna|Becky|Rita|Gina|Carla|Diane|Holly|Keisha|Laura|Monique|Nicole|Paula|Renee|Tina|Yvonne"),
 family=L("O'Malley|Kowalczyk|Sullivan|Ramos|Washington|Murphy|Russo|Jackson|Fitzgerald|Delgado|Brennan|Moretti|Patterson|Gallagher|Dominguez|Reilly|Thompson|Bianchi|Henderson|Kelly|Ortiz|Novak|Doyle|Carter|Flanagan"),
 nick=L("Badge|Cuffs|Pepperspray|Donut|Patrol|Siren|Blue Line|Dispatch|Night Shift|Precinct|Hard Case|Beat Cop|Paddy Wagon|Riot Shield|Tazer|Billy Club|Stakeout|Interrogator|Detective|Rookie|Desk Sergeant|Bulletproof|Code Three|Pursuit|Roadblock|Squad Car|Overtime|By-the-Book|Bent Copper|Ticket|Warrant|Lockup|Bail|Chief|Mugshot|Fingerprint|Ballistics|Cold Case|Desk Jockey|Flatfoot|Gumshoe|Bluecoat|Riot Squad|K-9|Nightstick|Holdout|Precinct Nine|Blacklist|Undercover|Ten-Four"),
)

for k,v in F.items():
    for part in ("male","female","family","nick"):
        lst=v[part]
        d=[x for x in set(lst) if lst.count(x)>1]
        assert not d,(k,part,d)
    print(k, {p:len(v[p]) for p in v}, sum(len(v[p]) for p in v))
