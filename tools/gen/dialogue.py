# Vendor talk lines (owner, 12:35 2026-12-05). Read by gendialogue.py, which writes Core/Dialogue.reds.
#
# Original writing for RealNRAGE. Placeholders, filled in at run time:
#   {gang} faction name, {other} a second faction, {name} full name, {nick} nickname, {title} rank title,
#   {district} district name, {cost} price in eddies.
# Lines are picked at random and never repeat until most of their pool has been used, so order doesn't matter.
# Unlike names and titles, nothing saves an index into these lists: they can be edited freely.

D = {}

# ---- V ----

# V asks what's going on.
D["AskNews"] = [
    "What's the word on the street?",
    "Anything going down I should know about?",
    "Heard anything lately?",
    "What are people talking about?",
    "Catch me up. What's new?",
    "Anything worth hearing?",
    "So what's the buzz around here?",
    "You hear things. What have you heard?",
    "Fill me in. What's moving?",
    "Who's doing what to who these days?",
    "Talk to me. What's the gossip?",
    "Got any news for me?",
    "What's the street saying?",
    "Anything change since I was last here?",
    "What's got everyone on edge?",
    "Tell me something I don't know.",
    "News. Whatever you've got.",
    "What's going around?",
    "Spill. What's the latest?",
    "Anything I should be worried about?",
    "Been quiet? Or is it just me?",
    "Give me the word, choom.",
    "Who's been asking questions?",
    "What's the talk this week?",
    "Help me out. What's happening out there?",
]

# V asks for something real on a gang.
D["AskInfo"] = [
    "I need a name. Someone who matters to the {gang}.",
    "Who's calling the shots for the {gang} these days?",
    "Point me at someone in the {gang}. Someone with weight.",
    "Give me something on the {gang}. Something real.",
    "I want to know where the {gang} keep their people.",
    "Who in the {gang} should I be talking to?",
    "Need to find one of the {gang}'s bigger fish.",
    "Where do the {gang} hole up?",
    "Sell me a name in the {gang}.",
    "I'm looking for someone high up in the {gang}.",
    "The {gang}. Who runs things below the top?",
    "Got a lead on the {gang}? I'm paying.",
    "Tell me who matters in the {gang}, and where they sleep.",
    "I hear you know the {gang}. Prove it.",
    "Somebody in the {gang} owes me. Help me find them.",
    "Need a door to knock on. {gang} door.",
    "Names, places. {gang}. Go.",
    "What do you know about the {gang} pecking order?",
    "Who in the {gang} won't see me coming?",
    "You've seen the {gang} come through. Who's the one giving orders?",
    "I want a {gang} lieutenant. Where?",
    "Give me a {gang} name I can use.",
    "Who's climbing in the {gang}? Where can I find them?",
    "Got anyone in the {gang} worth my time?",
    "Eddies for a {gang} address. Deal?",
]

# ---- vendor: no deal ----

# Too much heat around here: they won't be seen talking to V. {gang} is the hottest faction around.
D["RefuseHeat"] = [
    "Not here, choom. The {gang} have eyes on this whole block.",
    "You know who runs this street? The {gang}. Walk away.",
    "Can't. The {gang} would know before you hit your ride's door.",
    "Buy chrome or move your boots. I'm not talking.",
    "Keep your voice down. The {gang} pay people to listen.",
    "I've got family, choom. The {gang} know their address. Know their blood type, too.",
    "No way. Last gonk who talked about the {gang} is still missing. Still.",
    "Do I look like a gonk? Not with the {gang} this wired.",
    "Wrong stall, wrong day. Take your luck to the next block.",
    "You're bad for business, V. The whole street knows the {gang} want you flatlined.",
    "I didn't see you, you didn't ask. Got it?",
    "The {gang} came by this morning asking about you. So no.",
    "Talking to you is how people end up in the bay with their chrome stripped.",
    "Eddies don't spend when you're flatlined. Pass.",
    "Not with the {gang} parked across the street. Look. No, don't look.",
    "Whatever you're slinging, I'm not buying. Scram, merc.",
    "Lips sealed. Ripperdoc's orders. {gang} ripperdoc.",
    "I like my kneecaps organic and unbroken.",
    "No. And stop coming by. Cams notice. People notice.",
    "The {gang} pay better than you, and they hit harder. Preem people skills.",
    "Stall's open, mouth's closed.",
    "I've got nothing to say about the {gang}. Ever.",
    "Too hot. Come back when the {gang} come down off their stims.",
    "You hear that? Static. That's me not talking.",
    "Nova no. Not today, not to you.",
    "Every word I say to you costs me twice, once in eddies, once in blood. Forget it.",
    "Somebody's watching us right now. Camera, drone, or just a gonk with a grudge. Bet on it.",
    "I'd love to help. I'd love to keep my heart organic more.",
    "Ask me again and I'll ping the {gang} myself.",
    "Not worth it. Not for all the eddies in Night City.",
    "Hey, I sell product. That's all I do. Copy?",
    "You're a walking target, merc. I'm clearing the line of fire.",
    "Read the street, choom. The {gang} own it.",
    "Scram before someone snaps a holo of us talking.",
    "Nothing to say. Have a preem day.",
]

# They refused V a little while ago and V asked again.
D["RefuseAgain"] = [
    "Asked and answered, choom. Still no.",
    "Didn't hear me the first time?",
    "Same answer as before. Walk it off.",
    "You again? Same street, same no.",
    "Still no. Give it a rest.",
    "Not now. Maybe not ever.",
    "I told you already. Drop it.",
    "Stop asking. It's getting noticed.",
    "Persistent, aren't you? Still no.",
    "What part of no didn't compute?",
    "Come back when the street cools off. Not before.",
    "Nope. Try again never. That's a timestamp.",
    "My answer didn't expire, choom.",
    "Asking twice won't make me braver.",
    "Again? Seriously? Reboot your brain, V.",
]

# V can't pay {cost}.
D["Broke"] = [
    "That's {cost} eddies. Your chip's running on fumes.",
    "No eddies, no talk. {cost}, and the price doesn't flicker.",
    "Come back when your account stops flatlining. {cost}.",
    "I don't run a charity clinic. {cost} or nothing.",
    "Words cost eddies, merc. {cost}. You're broke as a gonk.",
    "Nice try, choom. Pay up first. {cost}.",
    "That kind of talk is {cost}. Check your chip.",
    "Broke? Then so's this conversation. Flatlined.",
    "{cost} eddies. I'll wait. Actually, no. I won't.",
    "Eddies first. Your chip's light.",
    "Scrape up some eddies, then we'll talk.",
    "Data isn't free and you aren't flush.",
    "Short again? Fence a gun, come back.",
    "Talk is cheap. Mine's {cost}. Don't look at me like that.",
    "No credit. Never credit. I've seen what Arasaka does to debtors.",
]

# Nothing V hasn't already heard: no charge.
D["NothingNew"] = [
    "Nothing you haven't already heard on the feeds.",
    "Same old static. Keep your eddies.",
    "Dead quiet since last time. Save your eddies.",
    "I've got nothing new. Straight up, choom.",
    "Street's dry today. Come back when the neon flickers.",
    "You already know everything I know. Which is nothing.",
    "Nothing worth charging you for.",
    "Dead air, choom. Try tomorrow, after the next blackout.",
    "Nobody's said anything new. Weird, right? Smells like a deadline.",
    "Slow week on the wire. Keep your eddies.",
    "Ask me again in a day or two.",
    "I'm tapped out. Nothing fresh.",
    "Zilch. Even the rumours are reruns of old braindances.",
    "If I hear something, you'll be first. Well. Second. Maybe third.",
    "Nothing. And I wouldn't charge you for nothing.",
    "All quiet. Too quiet, if you ask me. Smells like a setup.",
    "No news is good news. Right? Right?",
    "Everybody's keeping their heads down. Me too. Mine's chromed, I want it attached.",
    "Got nothing. Check back soon.",
    "Not a whisper on the wire since you last asked.",
]

# Nothing on that faction they could sell: no charge.
D["NoLead"] = [
    "The {gang}? Nothing you don't already know, chummer.",
    "I'm dry on the {gang}. Keep your money.",
    "Can't help you there. The {gang} keep their ICE tight.",
    "Whoever you're after, nobody's talking about them.",
    "Nothing on the {gang} I'd stake my name on.",
    "You know more about the {gang} than my whole data shard by now.",
    "The {gang} aren't saying anything worth the data.",
    "I've got nothing that'd be worth the eddies.",
    "Ask around. I'm out on the {gang}.",
    "Not a name, not a place. Sorry, choom. Totally dry.",
    "Haven't seen any {gang} with weight come through lately.",
    "Nothing new on them. Try again later.",
    "Even the {gang}'s runners don't know that one. And they know everything.",
    "I'd be guessing. You don't pay good eddies for guesses.",
    "Blank. The {gang} went dark, like a street after a blackout.",
    "No leads. Not today. Maybe after the next cycle.",
    "That's above my bandwidth. Way above.",
    "Nobody's selling that. Not even a fixer.",
    "Come back in a few days. Maybe.",
    "I know who sells the {gang} their iron. That's it.",
]

# They sold V a lead today already.
D["InfoWait"] = [
    "I already gave you what I had today. Buffer's empty.",
    "One name a day. Rules are rules, even in Night City.",
    "Come back tomorrow. Let me tap a few lines.",
    "Tapped out for today. Let my sources recharge.",
    "I need a day to hear something new.",
    "Already sold you one. Don't get greedy, choom.",
    "Tomorrow. Maybe I'll have more.",
    "Let the smoke clear on the last one first.",
    "Nothing until I hear more. Give it a day.",
    "I'm not a vending machine, choom. Not even a Chimichanga one.",
    "Patience, choom. Tomorrow.",
    "You already cleaned me out. Wiped the drive.",
]

# ---- vendor: a lead (paid) ----

D["Lead"] = [
    "{title} of the {gang}. Goes by {nick}. Holes up in {district}.",
    "You want {nick}. {title}, {gang}. Look in {district}.",
    "{name}. {title} for the {gang}. Got a place in {district}.",
    "There's a {title} called {nick}. Sleeps somewhere in {district}.",
    "Try {name}. {gang}, {title}. They're in {district} most nights.",
    "{nick}'s your guy. {title} with the {gang}. {district}, last I heard.",
    "Name's {name}. Runs as {title} for the {gang}. Hideout's in {district}.",
    "Go to {district}. Ask for {nick}. Actually, don't. Just look. Preem advice.",
    "The {gang} have a {title} named {nick}. Hiding out in {district}.",
    "{name}, {title}. The {gang} keep them tucked away in {district}.",
    "You didn't hear it from me, choom: {nick}, {gang}, {district}.",
    "{title} {nick}. {gang}. They've got a spot in {district}.",
    "Somebody saw {nick} going in and out of a place in {district}. {title} for the {gang}.",
    "{nick}. Moves product for the {gang} as {title}. Chrome all over. {district}.",
    "Want weight in the {gang}? {name}, {title}. {district}.",
    "Heard {nick} took over a hideout in {district}. {title} now.",
    "{name}. {gang} {title}. Holed up in {district}. Bring friends. Bring flatline-grade friends.",
    "I sold a crate to {nick} last week. {gang} {title}. Delivered to {district}.",
    "{nick} runs things in {district} for the {gang}. {title}.",
    "There's a {gang} {title}, {name}. Hangs around {district}.",
    "You'll find {nick} in {district}. {title}. Watch yourself.",
    "{title} {name}. The {gang} think nobody knows about the place in {district}.",
    "Delivery drone says {nick} gets noodles sent to {district}. {gang}, {title}.",
    "{nick}. Don't let the handle fool you. {title}, {gang}. {district}.",
    "Try {district}. {gang} {title} called {nick} keeps a crew there.",
    "The {gang} answer to {name} around {district}. {title}.",
    "{nick} owes half the block. {title} in the {gang}. {district}.",
    "Got a name for you. {name}. {title}, {gang}. {district}. We're square.",
    "Ripperdoc I know patched up {nick} in {district}. New chrome, old grudge. {title}, {gang}.",
    "{name}, the {gang}'s {title}. They don't leave {district} much.",
    "My cousin runs numbers near {nick}'s spot in {district}. {gang} {title}.",
    "The {gang} {title}? {nick}. {district}. Delete my face from your memory.",
    "{nick}. Comes and goes from {district} with a crew. {title}.",
    "Go knock in {district}. {name} answers. {gang}, {title}.",
    "{title} named {nick}. {gang}. Last seen in {district}, jacked on stims and grumpy.",
]

# ---- vendor: news (paid) ----

# Someone with a grudge is coming for V. No spoilers: never about someone V thinks is dead.
D["NewsHunter"] = [
    "{nick} from the {gang} is asking about you. Loudly.",
    "Word is {nick} wants you flatlined. Personally. With a side of chrome.",
    "The {gang}'s {nick} has been showing your picture around.",
    "Somebody called {nick} paid a kid to follow you. Watch your back.",
    "{nick}'s telling anyone with a feed they're coming for you.",
    "Heard {nick} cleaned their iron last night. Said your name twice. Slowly.",
    "{gang} are restless. {nick} most of all. They want you.",
    "Be careful. {nick} is hunting, and you're the game.",
    "{nick} put the word out: they're the one who gets you.",
    "If you see {nick}, run or shoot. They won't talk first.",
    "The {gang} say {nick} hasn't slept since you two met.",
    "{nick} was in here buying ammo. Crates of it. Your kind of trouble, V.",
    "There's a {gang} named {nick} keeping score. You're top of the list.",
    "{nick}'s got a grudge, a ride and your address. Probably. Maybe a drone.",
    "Don't take the usual route home. {nick}'s out hunting.",
    "{nick} drinks to your funeral every night. Early, I'd say.",
    "Some {gang} called {nick} swears they'll finish what you started.",
    "{nick} asked me if you'd been by. I said no. You owe me.",
    "Heard {nick} saying they know your routine. Change it.",
    "{nick} from the {gang} is coming. Soon, from the sound of it.",
    "Your name's on {nick}'s lips. That's never good.",
    "Somebody's been bragging about taking you down. {nick}, {gang}.",
    "{nick} doesn't forgive. Doesn't reboot. Doesn't forget.",
    "{nick}'s been seen near your places. Twice.",
    "The {gang} are letting {nick} off the leash. For you.",
]

# The faction with the most heat around here is angry with V.
D["NewsHot"] = [
    "The {gang} are wound tight around here. Your name keeps coming up.",
    "Every {gang} on this street has your face in their feed now.",
    "{gang} doubled the guys on the corners. Guess why.",
    "You've got the {gang} spooked and angry. Bad cocktail, choom.",
    "The {gang} talk about you like you're a braindance horror, choom.",
    "Saw {gang} scanning IDs at the noodle stand. Looking for you.",
    "If I were you, I'd stay out of {gang} turf for a while.",
    "The {gang} pinned your holo to their wall. Knives included.",
    "{gang} runners are out all night. They're hunting for something. You.",
    "Half the block's afraid of you. The {gang} half wants you dead.",
    "The {gang} are pulling in favours. You're the reason.",
    "Lot of {gang} chatter about some merc. Sounds like you.",
    "The {gang} have been rough with everyone since you showed up.",
    "Keep poking the {gang} and they'll send their best.",
    "The {gang} are short on patience and long on guns. Thanks to you.",
    "I hear the {gang} have a nickname for you. Not a nice one.",
    "{gang} are scared of you. Scared people shoot first.",
    "You're bad news for the {gang} and they know it.",
    "Somebody painted over a {gang} tag last night. They blamed you.",
    "The {gang} are hiring muscle. Not hard to guess the job.",
    "Tension's high with the {gang}. One spark and the block goes nova.",
    "Everyone's waiting to see what the {gang} do about you.",
    "The {gang} don't sleep much since you started on them.",
    "Your face is a hot topic with the {gang}.",
    "The {gang} are counting their dead and adding your name to the bill.",
]

# The faction around here doesn't care much about V (yet).
D["NewsCalm"] = [
    "The {gang} run this street, but you're not on their list. Yet.",
    "The {gang} don't much care about you. Enjoy it while it lasts.",
    "Quiet with the {gang}. They've got bigger problems than you.",
    "The {gang} are busy making money. Keep out of their way.",
    "You're a nobody to the {gang} right now. Best place to be.",
    "The {gang} haven't said your name. Not to me, anyway.",
    "Business as usual with the {gang}. Protection, product, the works.",
    "The {gang} are lazy today. Everybody's pinging, nobody's hunting.",
    "You could walk through {gang} turf and they'd shrug. For now.",
    "The {gang} have their eyes on their rivals, not you.",
    "No heat between you and the {gang}. Don't change that.",
    "The {gang} think you're some other merc's problem. Lucky, choom.",
    "Nobody in the {gang} is talking about you. Count your blessings.",
    "The {gang} are collecting dues and minding their own.",
    "Calm. The {gang} want it that way, and so do I.",
]

# Two factions are at war.
D["NewsWar"] = [
    "The {gang} and the {other} are at war. Stay off the border.",
    "Bullets flying between the {gang} and the {other}. Every night.",
    "{gang} versus {other}. Ugly one. Bodies in the street.",
    "Somebody from the {other} hit a {gang} spot. Now it's war.",
    "The {gang} want the {other} gone. Whole city's holding its breath.",
    "War's on: {gang} and {other}. Bad for business, preem for ripperdocs.",
    "The {other} and the {gang} are trading hits. Don't get caught in it.",
    "{gang} are pulling everyone off the street to fight the {other}.",
    "Heard the {gang} lost a crew to the {other} last night.",
    "The {other} hate the {gang} more than they hate you. Use that.",
    "Every {gang} with a gun is out looking for the {other}.",
    "War between the {gang} and the {other}. NCPD's staying out of it.",
    "Watch the corners. The {gang} and {other} are at it again.",
    "The {gang} put eddies on {other} heads. Any head will do.",
    "{other} torched a {gang} ride outside. Smell of burnt synth-leather's still here.",
    "If you're hitting the {gang}, now's the time. They're busy with the {other}.",
    "Funerals every day. {gang} and {other}, both sides.",
    "The {gang} and the {other} were never friends. Now they're worse.",
    "No more truce. {gang} and {other}, open war.",
    "The {other} want {gang} turf. The {gang} said no with bullets.",
]

# V killed someone recently (confirmed).
D["NewsVKill"] = [
    "Everyone's talking about {nick}. Or what's left of them.",
    "The {gang} are still burying {nick}. People know it was you.",
    "{nick} had friends. Now they have a reason.",
    "Heard you flatlined {nick}. The {gang} heard it too.",
    "{nick}'s seat in the {gang} is still warm. Someone's going to want it.",
    "Story's going round about you and {nick}. Ends badly for {nick}.",
    "They held a wake for {nick}. Your name was a toast. A bad one.",
    "The {gang} won't forget {nick}. Neither will their kin.",
    "{nick}'s dead and the {gang} are counting who's next.",
    "You made a statement with {nick}. The {gang} got the message.",
    "Kids on the corner are acting out how you got {nick}.",
    "Somebody's selling {nick}'s chrome already. Fast. Night City recycles.",
    "{nick} talked big. Flatlined all the same.",
    "The {gang} lost {nick}. Morale's low. Tempers aren't.",
    "Heard about {nick}. Messy. The {gang} are furious.",
    "Nobody thought anyone could take {nick}. Then you did.",
    "{nick}'s gone. The {gang} are shuffling their ranks.",
    "You put {nick} down. The street noticed.",
    "{nick}'s crew is scattering. Some say for good.",
    "People are scared of you since {nick}. Some are angry.",
]

# One gang member killed another's in a feud.
D["NewsFeudKill"] = [
    "{nick} of the {gang} got killed by the {other}. Street's tense.",
    "The {other} took out {nick}. The {gang} want blood.",
    "{nick} from the {gang} caught a bullet from the {other}. Dead.",
    "The {gang} lost {nick} to the {other}. Somebody'll pay.",
    "Heard the {other} flatlined {nick}. Bold move.",
    "{nick}'s dead. {other} bragging about it already.",
    "The {other} left {nick} in an alley. Message for the {gang}.",
    "Somebody from the {other} got {nick}. {gang} are counting their friends.",
    "{nick} of the {gang} won't be coming back. {other} saw to it.",
    "{gang} are hunting the {other} for what happened to {nick}.",
    "Feud's heating up. The {other} just took {nick} off the board.",
    "{nick} went to settle a score with the {other}. Didn't settle it.",
    "The {other} got lucky with {nick}. Or good.",
    "{nick}'s dead and the {gang} blame the {other}. Rightly.",
    "{gang} funeral tonight for {nick}. {other} not invited.",
]

# Someone stepped up a rank.
D["NewsStepUp"] = [
    "{nick} moved up in the {gang}. {title} now.",
    "The {gang} made {nick} a {title}. Watch that one.",
    "{nick}'s climbing. {title} for the {gang}.",
    "New {title} in the {gang}: {nick}. Ambitious type.",
    "{nick} got promoted. {gang} {title}. Probably stepped on somebody.",
    "Heard {nick} is {title} now. The {gang} reward the vicious.",
    "The {gang} gave {nick} a bigger chair. {title}.",
    "{nick} went up a rung. {title}. Wants to prove it.",
    "{gang} filled a seat. {nick}, {title}. Hungry for a reputation.",
    "{nick}'s {title} now. Expect them to make noise.",
    "{nick} is moving up fast in the {gang}. {title} already.",
    "The {gang}'s new {title} is {nick}. Hope you've never met.",
    "{nick} got bumped up. {title}. Celebrating all over town.",
    "{title} {nick}. Sounds good to them. Sounds bad for you.",
    "The {gang} needed a {title}. {nick} put their hand up.",
    "{nick} earned their stripes. {title} in the {gang} now.",
    "Somebody died, somebody climbed. {nick}'s {title} now.",
    "{nick}'s a {title}. The {gang} think it'll scare people.",
    "Promotion party for {nick}. {gang} {title}. Loud one.",
    "{nick} stepped up. The {gang} have a new {title}.",
]

# A gang took a hideout.
D["NewsTurf"] = [
    "The {gang} took a place off the {other} in {district}.",
    "{gang} kicked the {other} out of a hideout in {district}.",
    "New owners in {district}: the {gang}. The {other} didn't leave nicely.",
    "The {other} lost a spot in {district}. The {gang} moved right in.",
    "Turf changed hands in {district}. {gang} up, {other} down.",
    "The {gang} are flying their colours in {district} now.",
    "Big fight in {district}. The {gang} won. The {other} are licking wounds.",
    "{district} has new landlords. The {gang}.",
    "The {other} won't be going back to {district}. {gang} saw to it.",
    "Heard the {gang} grabbed an {other} spot in {district}. Bloody.",
    "The {gang} are spreading out. Took a place in {district}.",
    "{district}'s got a {gang} hideout now. Used to be {other}.",
    "The {gang} pushed into {district}. The {other} are fuming.",
    "{other} got hit hard in {district}. {gang} took the whole place.",
    "Watch {district}. The {gang} just moved in.",
]

# NCPD picked someone up.
D["NewsArrest"] = [
    "NCPD grabbed {nick} from the {gang}. Off the street for a while.",
    "{nick}'s in a cell. The {gang} are short one.",
    "Cops pulled {nick} in. The {gang} think someone talked.",
    "{nick} got nabbed by NCPD. Don't look at me.",
    "The {gang} lost {nick} to the badges. Raid at dawn.",
    "{nick}'s been booked. The {gang} are looking for the rat.",
    "Saw NCPD drag {nick} out. {gang} weren't happy.",
    "{nick} went away. NCPD finally got one.",
    "Arrest on the block. {nick}, {gang}. Long sentence, I hear.",
    "{nick} is cooling off in a cell. The {gang} are cooling off on nobody.",
    "The {gang} are paranoid since NCPD picked up {nick}.",
    "{nick}'s off the board. NCPD, not you. This time.",
]

# Someone turned on their boss.
D["NewsBetrayal"] = [
    "{nick} knifed their own boss in the {gang}. Took the seat.",
    "Coup in the {gang}. {nick} came out on top.",
    "{nick} turned on the {gang} brass. Now they're the brass.",
    "The {gang} have a new boss. {nick} didn't wait to be asked.",
    "{nick} sold out their boss. {gang} politics, choom.",
    "Inside job in the {gang}. {nick} climbed over a body.",
    "{nick} took their boss's chair. With the boss still in it.",
    "Loyalty's cheap in the {gang}. Ask {nick}.",
    "The {gang} are split since {nick} made their move.",
    "{nick} pulled a fast one in the {gang}. Seat's theirs now.",
    "{nick} decided they deserved a promotion. Took it.",
    "Nobody trusts {nick} now. Nobody dares say it, either.",
]

# Someone switched sides.
D["NewsDefection"] = [
    "{nick} left the {gang}. Running with the {other} now.",
    "The {gang} lost {nick} to the {other}. Traitor, they say.",
    "{nick} switched colours. {other} now. {gang} want them dead.",
    "Heard {nick} jumped ship to the {other}.",
    "{nick}'s with the {other} now. The {gang} put a price on them.",
    "{nick} walked out on the {gang}. Straight into the {other}.",
    "The {other} picked up {nick}. Used to be {gang}.",
    "{nick} defected. The {gang} are burning their stuff.",
    "Turncoat news: {nick}, {gang} to {other}.",
    "{nick} thinks the {other} pay better. The {gang} think they're dead.",
]

# A faction put a price on V.
D["NewsContract"] = [
    "The {gang} put a price on your head. A big one.",
    "There's a contract out on you. {gang} money.",
    "Every gonk with a gun wants the {gang}'s bounty on you.",
    "You know there's a {gang} contract on you, right? Right?",
    "The {gang} are paying for your corpse. Paying well.",
    "Bounty hunters in the bar last night. All talking {gang} eddies and you.",
    "The {gang} want you dead so badly they're paying strangers.",
    "Contract's real. {gang}. I'd lie low, if I were you.",
    "Someone showed me your face on a {gang} job board.",
    "The {gang} opened the wallet. For you. Not in a good way.",
    "Your price went up again. {gang} are serious.",
    "Half the city wants that {gang} bounty. Trust no one.",
    "Even I thought about it for a second. The {gang} pay that well.",
    "You're worth more dead than I make in a year. {gang} contract.",
    "The {gang} contract has your name, your face and your ride.",
]

# Nothing about the gangs to tell: free, a bit of city colour.
D["Quiet"] = [
    "Nothing on the gangs. The city just keeps grinding.",
    "Rent's up, prices are up, nobody's shooting anybody. Weird week in Night City.",
    "Corpo traffic's jammed again. That's my big news.",
    "No gang news. The cops are bored and so am I.",
    "Quiet on the street. Even the rats are taking a break.",
    "Somebody saw a Trauma Team AV land on a roof. That's all I got.",
    "Gang stuff? Nah. People are too busy working double shifts.",
    "Heard a braindance rig blew up in somebody's face. Not gang related.",
    "Nothing worth paying for. The city's holding its breath.",
    "The gangs are quiet. Means something's coming. Or nothing.",
    "Smog's thick, eddies are thin. That's the news.",
    "All quiet. I'm not charging you for quiet.",
    "My supplier's late again. Biggest drama on the block.",
    "Somebody's cat went missing. That's the headline.",
    "Gangs are lying low. Maybe they're scared of somebody.",
    "Nothing big. Just the usual sirens.",
    "No word on anybody. Ask me tomorrow.",
    "MaxTac rolled through last night. Gangs are keeping their heads down.",
    "Some corpo suit got mugged downtown. Not our kind of news.",
    "Gangs? Nope. Price of synth-meat went up again, though.",
]

# ---- Phase 4: what a person remembers about V. Said before their answer (or alone when they won't talk). ----

# V hurt or threatened them once.
D["MemThreatened"] = [
    "You again. Keep your hands where I can see them.",
    "I haven't forgotten what you did. Make it quick.",
    "Don't try anything. I'm watching you.",
    "Last time you scared me half to death. Say what you want.",
    "My hands are still shaking from the last time. Talk.",
    "You're not welcome here, but your eddies are. Barely.",
    "I remember your face. And the iron. Mostly the iron.",
    "Don't point anything at me. Please. Just ask.",
    "I'll serve you. I won't like it.",
    "You hit me once. I'm not going to forget it.",
    "Stay on that side of the counter, V.",
    "Everyone warned me about you. They were right.",
    "I kept my mouth shut about what you did. Don't make me regret it.",
    "Keep it civil this time, alright?",
    "Make it fast. I've had enough of you for one lifetime.",
    "My insurance doesn't cover you. Be nice.",
    "I'm only talking because you're standing there.",
    "You scared me. I'm still sore about it.",
    "Not one wrong move. I mean it.",
    "Funny, I thought you'd gone for good.",
    "I'd throw you out if I thought it'd work.",
    "I pay for my trouble. Seems you have been the whole bill.",
    "Don't be that person again. Please.",
    "One more scare like that and I'm closing up for good.",
    "Oh, it's you. Great. Preem. Wonderful.",
    "You put me on the floor once. I remember the floor.",
    "Talk. Pay. Leave. That's how this works now.",
    "I've got a bat under here. Just saying.",
    "I told my family about you. They said stay away from you.",
    "Careful. Everyone's watching what you do in here.",
]

# V is a friend: visits often, likes them.
D["MemFriend"] = [
    "Good to see you, V. Come on in.",
    "Ah, my favourite customer. What do you need?",
    "Hey, choom. It's been too long. Where's my favourite merc?",
    "V! Perfect timing. I was just thinking about you.",
    "There's the face I like seeing. Go ahead.",
    "You know you're always welcome here.",
    "For you, the good stuff. What can I do?",
    "Pull up a crate. What's on your mind?",
    "Look who it is. Business or just a chat?",
    "V, you're a lifesaver. Ask me anything. On the house, almost.",
    "I was hoping you'd stop by.",
    "Always a pleasure. Go on, what's the question?",
    "Back again! Good. I like regulars.",
    "You're one of the good ones, you know that?",
    "Hey, V. I kept something back for you. Later. Ask first.",
    "Welcome back. The street's been asking after you.",
    "My day just got better. What do you need?",
    "Friend of the house. Talk to me.",
    "If everyone were like you, I'd sleep better.",
    "Come in, come in. Don't let the draft in.",
    "Ha! Knew I'd see you today.",
    "V. Good. Somebody sensible walked in.",
    "There you are. You owe me a story.",
    "You're good for the neighbourhood. Ask away.",
    "I'd tell you anything. Well. Almost anything.",
    "Hey, V. Tough day? Sit a second.",
    "Always glad when it's you at the door.",
    "Hey, you. I vouched for you the other day.",
    "Look who's here. Like old times.",
    "Easy day now that you're here. Go on, choom.",
]

# V cleaned out gangs around here.
D["MemHelped"] = [
    "Hey, you're the one who dealt with the {gang} round here. Thank you.",
    "Whatever you did to those {gang} guys, it's quieter now. Thanks.",
    "People in {district} are saying good things about you.",
    "Since you showed up, the {gang} don't come by as much. I owe you.",
    "You're the reason I opened on time this week. Thanks, V.",
    "Folks around here noticed what you did. We won't forget it.",
    "The {gang} left me alone today. First time in months. That's you.",
    "I heard what you did to the {gang}. Keep it up.",
    "You made {district} safer. Don't think nobody noticed.",
    "My collections guy hasn't shown. Good riddance. Thanks, V.",
    "Everybody on the block owes you a drink.",
    "You took a load off this street, V. Go on, ask.",
    "I'm saying nothing and everything: thanks.",
    "Somebody finally pushed back at the {gang}. It was you.",
    "You've got friends here now. Remember that.",
    "People talk. The talk about you is good, for once.",
    "The {gang} used to squeeze me. Not lately. Thank you.",
    "I'll go easy on the price. You earned it.",
    "You scared off the right people, V.",
    "I owe you one. More than one, maybe.",
    "Word gets round. They say you're good for {district}.",
    "Whatever they pay you, it isn't enough. Ask me anything.",
    "That {gang} trouble stopped. Because of you. I know.",
    "You've got a lot of quiet fans out here.",
    "My kids sleep better. Thanks, V.",
    "Keep this up and they'll name a street after you.",
    "I'd like to help however I can. Name it.",
    "Half the street's got your back now.",
    "Heard you hit the {gang} again. I poured one out. For them? No.",
    "Good work out there. I mean it.",
]

# They are afraid of V.
D["MemWary"] = [
    "Look, I don't want trouble, V. Just ask.",
    "I'll tell you whatever you want. Just don't hurt me.",
    "Everyone says you're a walking flatline. I believe them.",
    "Please, keep your voice down. People are watching.",
    "I'll help. I'm not looking for a fight.",
    "I heard what you did to the {gang}. You can have my full cooperation.",
    "Whatever you need. Quickly, if you can.",
    "I don't want to be on your list, V.",
    "Don't take it personally if my hands shake.",
    "You've got a reputation. I'd like to keep my teeth.",
    "I'll be honest with you. You scare me.",
    "Not here. Not near the shutters. Just ask.",
    "Right. Yes. How can I help? Please.",
    "I never said a thing about you. Never.",
    "I'm a small man with a small shop. Be gentle.",
    "Tell me what you need. Fast.",
    "I'm on your side. Obviously. Always was.",
    "The way people look at you... I'd rather they didn't look here.",
    "Say the word. Anything. I'll even rig the scanner.",
    "I don't want my name on anyone's mouth. Especially yours.",
    "Easy, easy. I'm all yours.",
    "I keep hearing your name. In whispers.",
    "Please. Whatever it is, I'll do it.",
    "You're terrifying, and I mean that respectfully.",
    "I'd tell you my mother's secrets. Just ask.",
]

# First time they talk to V.
D["MemFirst"] = [
    "New face. Fresh chrome? What do you need?",
    "Haven't seen you before. Make it quick, choom.",
    "Do I know you? No? Alright.",
    "Another customer. Another day in Night City. Go ahead.",
    "You're new around here. Be careful who you ask.",
    "Never met you. Let's keep it that way until you pay.",
    "Strangers get the standard rates. What do you want?",
    "I don't know you. Introduce yourself with a few eddies.",
    "Well, hello. First time? Alright.",
    "Hello, stranger. Speak up, the AC's loud.",
    "I don't talk to people I don't know. Unless they pay.",
    "Fresh face. Welcome to {district}. Don't make a mess.",
    "I like new people. Newcomers pay more. Joking. Mostly. Eddies don't smell.",
    "You're not from round here, are you?",
    "First time I've seen you. Say your piece.",
    "Alright, new customer. What'll it be?",
    "I've got no history with you. Let's keep it clean.",
    "Never seen you. You look like trouble. Ask anyway.",
    "Strangers talk to me for a price. What's yours?",
    "You look like you've got questions.",
    "Welcome. Don't touch anything you won't buy.",
    "New in the neighbourhood? Word travels fast here.",
    "Hello there. What can I tell you?",
    "Introductions are free. Information isn't.",
    "Don't think we've met. Go ahead.",
]

# District rumours about what V has been doing (said by anyone who has heard).
D["RumourV"] = [
    "They say someone matching your description took down a {gang} crew in {district}.",
    "Word is you've been busy with the {gang}.",
    "Half of {district} is feeding on you and the {gang}.",
    "I heard you went after a {gang} boss and walked away.",
    "Somebody's telling stories about you and the {gang}. Good ones.",
    "The {gang} are cursing your name. Out loud, in three languages.",
    "Rumour in {district}: you dropped a {gang} lieutenant.",
    "A kid told me you beat a {gang} man with your bare hands. True?",
    "People swear you're the one hunting the {gang}.",
    "They say the {gang} are scared to walk alone now.",
    "There's talk. {gang} talk. Your name's in it.",
    "A man came in last night. Said the {gang} want you bad.",
    "Heard you spared a {gang} man. Some call that smart, some call it soft.",
    "The street says you can't be killed. The {gang} aren't convinced.",
    "I heard you tore through {district} last night.",
    "Everybody knows what you did to the {gang}. Even the drones.",
    "Some say you're a hero. Some say you're bad for business.",
    "The {gang} put the word out. About you. Not friendly.",
    "My cousin in {district} swears he saw you with the {gang}. Fighting, not drinking.",
    "People keep telling me stories about you. I just nod and sell.",
    "They say you make the {gang} look small.",
    "Rumour says there's a price on you. Rumour usually knows.",
    "Don't know if it's true, but they say you took on the {gang} alone.",
    "You've become a story in {district}. Might be good, might be bad.",
    "Heard the {gang} lost a few people because of you.",
    "People point when you pass. You've noticed?",
    "Everyone's got a version of what happened. Mine's the best.",
    "The {gang} are rattled. You did that.",
    "The way people tell it, you're the new law in {district}.",
    "Sources say you made a name this week. In the wrong places too.",
]

# ---- Phase 4: texts from people V knows (variant = line index, never the same twice running) ----

# A friend thanks V for what V did to the gangs near them.
D["TextThanks"] = [
    "Heard what you did to the {gang}. {district} sleeps a little easier. Thanks, V.",
    "Street's quiet today, and I think that's down to you. Thanks, V.",
    "You cleared out some {gang} trouble. I won't forget it.",
    "Just a message to say thanks for what you did about the {gang}. That's all.",
    "People here are saying your name. In a good way, for once.",
    "My shutters stayed up all day. First time in weeks. Thanks, V.",
    "Drinks are on me next time. For the {gang} thing.",
    "You did right by {district}. Come by anytime.",
    "No {gang} knocking at my door this week. You did that.",
    "I owe you more than a text. Come by and I'll show you.",
    "Whatever you're doing out there, it's working. Thanks.",
    "People talk. They talk well of you. Keep it that way.",
    "Not many do what you do. Thank you, choom.",
    "I'd still be paying the {gang} if it wasn't for you.",
    "Customers asked about you today. Good things. Just so you know.",
    "Folks in {district} look out for you now. Remember that.",
    "I heard sirens and then nothing. Then I heard it was you. Thanks.",
    "Business is up since the {gang} backed off. I'll make it up to you.",
    "You're a good person to have around. Say hi sometime.",
    "Just checking you're alright. And saying thanks.",
]

# A friend asks a favour: hit a gang that is squeezing them.
D["TextFavour"] = [
    "V, a favour. The {gang} are squeezing me again. Put one of them down and I'll make it worth your while. {cost} eddies.",
    "Hey. The {gang} keep leaning on {district}. Hurt one of theirs, I'll pay {cost}. Quick, before they collect again.",
    "I wouldn't ask, but the {gang} are everywhere. A beating for one of them is worth {cost} to me. Today only.",
    "Need a favour. Someone from the {gang}, down. {cost} eddies from me. You know where to find them.",
    "The {gang} took my delivery. Take one of theirs. I'll give you {cost}. Tonight.",
    "They're asking for protection money again. Send the {gang} a message. {cost} eddies, from my pocket.",
    "If you're round {district}, the {gang} could use a lesson. I'll cover {cost}.",
    "Can you do me a quiet favour? The {gang}. One of them. {cost} eddies. Before dawn.",
    "The {gang} cost me a week's takings. Make one of them pay for it. {cost} is yours.",
    "You're the only one I trust with this. A {gang} man, down. {cost}. Don't tell anyone I asked.",
    "I put up with the {gang} for months. No more. {cost} if you handle one of them today.",
    "Favour for a friend: the {gang} need reminding who runs {district}. {cost} from me.",
    "A small job. A {gang} crew's been hassling my customers. Drop one and I'll pay {cost}.",
    "I know it's a lot to ask. A {gang} man needs a bad night. {cost}, on the spot.",
    "Whatever you're doing, do it to the {gang}. I'll add {cost} to your pocket if you do it today.",
]

# V did it: they pay.
D["TextFavourDone"] = [
    "Heard it from three people already. The {gang} won't forget this. Here's your {cost}, as promised.",
    "You did it. {cost} is in your account. Thanks, V.",
    "That {gang} thing is settled. {cost}, as agreed. And my thanks.",
    "No questions. {cost} sent. You're one of the good ones.",
    "Done and done. {cost} on its way. Come by for a drink on me.",
    "I watched from the shutters. Wonderful. {cost} sent.",
    "The {gang} are rattled. My thanks, and {cost}.",
    "Everyone's talking. {cost} sent. Don't spend it all in one place.",
    "You came through. {cost}, as promised. I won't forget it.",
    "Clean work. Here's {cost}. We're even. Almost.",
    "My takings are safe again. {cost} for you. Thanks, choom.",
    "The street's different today. {cost} sent, with my respect.",
]

# Light romance (Phase 4c): a person who has grown fond of V sends a warm text
D["TextFond"] = [
    "Thinking about you. Stay safe out there, V.",
    "Saw something that made me smile and thought of you. Just that.",
    "Don't be a stranger. I like it better when you're around.",
    "Couldn't sleep. Wondered how you were doing.",
    "Come by when you can. I'd like that.",
    "You crossed my mind today. Twice. Don't let it go to your head.",
    "Hope you're eating something that isn't from a vending machine.",
    "The place feels different when you're not around. Just saying.",
    "Be careful tonight. I mean it.",
    "If you need somewhere quiet, you know where I am.",
    "I saved you something. Don't ask what. Come and see.",
    "Rain's started in {district}. Nice night to have company.",
    "Whatever happens out there, you've got someone in your corner.",
    "You're the best part of my week. Don't tell anyone I said that.",
    "Quick hello. That's all. Hello, V.",
    "I kept your name off the list when the {gang} came asking. Always will.",
    "Just a message to say I'm glad I met you.",
    "Take care of yourself. Somebody has to, and I'd rather it was you.",
    "Got a laugh out of something today. Wanted to share it with you.",
    "Come see me soon. I'll be pleased if you do.",
    "Can't stop smiling today. Your fault, I think.",
    "Night City's loud. You're easier to listen to.",
]

# Light romance (Phase 4c): a fond person who has not seen V for days
D["TextMiss"] = [
    "It's been a while. Everything alright?",
    "Haven't seen you around. I'm not worried. Much.",
    "Hope you're alive and well. A message would be nice.",
    "The place is quieter without you. Come by.",
    "Been days. Don't make me come looking.",
    "Still thinking about you. Don't leave it too long.",
    "I keep expecting you to walk in. Where've you been?",
    "Say something, V. Anything. Just so I know you're fine.",
    "You owe me a visit, V. I'll take it anytime.",
    "Missing you a bit. A lot, if I'm honest.",
    "I heard the {gang} are looking for you. Are you okay? Call me.",
    "Every time the door opens I look up. Come visit.",
    "The street's been asking after you. So have I.",
    "Don't be a ghost. Come by.",
    "I'm still here. Whenever you're ready.",
    "Wondering where you've got to. Call when you can.",
]

# Light romance (Phase 4c): a fond person greets V at the counter
D["MemFond"] = [
    "V. You came. I was hoping you would.",
    "There you are. I wondered when you'd turn up.",
    "Seeing you makes my day a bit better. What do you need?",
    "Come in, come in. For you, I always have time.",
    "You look tired. Sit a second before you ask me anything.",
    "I'm glad you're alive. Truly.",
    "Careful out there. I worry. What can I do for you?",
    "Hello, you. The usual, or something new?",
    "I kept a place warm for you.",
    "Look at you, still in one piece. I like that.",
    "Whatever you need, V. You know that.",
    "Good to see you. Really good.",
    "The best part of my day just walked in.",
    "I don't say it enough: I'm glad you're around.",
    "I was thinking about you just now. Funny.",
    "You always know when to turn up. Ask me anything.",
    "Come closer, it's cold. What brings you here?",
    "Someone told me you were hurt. I'm relieved. Now, what do you need?",
    "V. Smile for me, just once. There. What can I do?",
    "If anyone troubles you, send them to me. Now, what do you need?",
    "A friendly face at last. Go ahead, ask.",
    "Stay a moment longer if you can. Then ask.",
]

# ---- named shop owners (owner 20:33: Viktor said the same stranger lines as a street vendor) ----
# Lines for the first meeting and for a refusal, in the voice of the people V actually knows. Added at the end so the
# generic pools are untouched. {gang} is the hottest faction around.

D["MemFirstViktor"] = [
    "Doctor's rule: I patch people up, I don't take sides. Ask me about the {gang} and I know nothing.",
    "You came in bleeding once, V, that's all I know of you, and that's how I like it.",
    "I run a clinic, not a news stand. If it isn't a wound, I haven't seen it.",
    "The less I know about your business, the longer this door stays open.",
    "I listen to chests, not rumours. Take a number.",
    "Whatever you hear in this room stays in this room, because I choose not to hear it.",
]
D["RefuseHeatViktor"] = [
    "No. The {gang} send people here with bullet holes, and I forget their faces. I'll forget yours too.",
    "My patients on both sides trust me for one reason: I keep quiet. Out.",
    "Not today, V. I've got stitches to finish and a neutral reputation to keep.",
    "Ask someone with no oath. I'm a doctor.",
    "I won't be the voice that puts the {gang} on my doorstep.",
    "Walk it off, V. I don't talk and I don't take sides.",
]
D["MemFirstClaire"] = [
    "Look, V, you pay your tab and I pour the drinks. Gossip costs extra and I do not do it.",
    "I know your face, not your business. This is a bar, not a confessional.",
    "Fixers talk about jobs, not about who hates whom. I just run the place.",
    "Everyone in the Afterlife has a story, kid. I don't sell them.",
    "Ask me for a drink, ask me for a name at the bar, but do not ask me to whisper.",
    "Keep your voice down. Walls here listen better than I do.",
]
D["RefuseHeatClaire"] = [
    "No. The {gang} drink here too, and they tip well enough that I never heard a word.",
    "Drink up and drop it. I run a neutral house.",
    "Not tonight, V. I like this bar, and I like it standing.",
    "I serve mercs and gangers at the same counter. That only works because I say nothing.",
    "Ask Wakako if you want to hear the {gang} stories. I'm just the bartender.",
    "Hard no, kid. Order something.",
]
D["MemFirstMisty"] = [
    "Ooh, spirits are quiet about that, V. Come, sit, let me read what the cards want to say.",
    "I read the cards, not the street, sweetheart. But the cards love a curious one.",
    "The world whispers lots of things. Mostly to those who light a candle first.",
    "Hm. The tower card again. Ask me gently and maybe the cards answer.",
    "News? I only hear what the incense tells me, and today it smells of trouble.",
    "Sit down, V. I do not trade in gossip, but I do trade in signs.",
]
D["RefuseHeatMisty"] = [
    "The cards turned shy, V. The {gang} cast a very dark shadow over this block today.",
    "Not now, honey. My shop is a safe place, and I want it to stay that way.",
    "The spirits do not want to speak of the {gang}. Neither do I.",
    "Come back when the moon has changed its mind.",
    "I only see good things for those who do not ask this question.",
    "No, sweet V. Some answers get shops burned down.",
]
D["MemFirstYoko"] = [
    "Info is data and data costs. I know who you are, but not what the {gang} are up to.",
    "I sell chrome and I sell silence. Which one do you want?",
    "Edge Net does not do gossip, V. Maybe the shards you buy do.",
    "Whatever you hear on my counter, you heard from a stranger.",
    "My customers pay for hardware. I make a point of not caring who they hurt with it.",
    "I fix cyberware, not reputations. Ask me about firmware instead.",
]
D["RefuseHeatYoko"] = [
    "No can do. The {gang} buy upgrades here, and I mean to keep my regulars alive.",
    "That is not in the warranty. Try the next stall.",
    "I'd lose customers and a few fingers. Hard pass.",
    "Not with the {gang} on this block. Let me sell you something instead.",
    "I run diagnostics, not interviews. Out of my stall.",
    "Your rep is hot, V. Put a credit chip on the counter and a lid on the questions.",
]


# ---- named shop owners: every reply, in their own voice (owner 20:37) ----
# Naming: <generic category><Who>. Used ONLY when talking to that person (Talk.reds Named); gendialogue.py builds
# RNLines.Voice(who, genericCat) from these names. Viktor: weary, warm, dry-humoured doctor who keeps the clinic neutral.
# Claire: blunt, brisk Afterlife boss behind the bar. Misty: gentle, mystic, "honey", cards and incense.
# Yoko: curt, transactional chrome dealer.

D["RefuseAgainViktor"] = [
    "I said no, kid, and my answer hasn't aged any better.",
    "Still no. Sit down, I'll check that wound instead.",
    "Asked and answered, V. Let me work.",
    "My oath didn't change overnight. Neither did my answer.",
    "Go home, V. Eat something. Stop asking me this.",
]
D["RefuseAgainClaire"] = [
    "Already told you, kid. Not at my bar.",
    "Same answer as before. Drink or move.",
    "You deaf, V? I said no.",
    "Ask me again and the tab doubles.",
    "Nope. Take it up with Wakako.",
]
D["RefuseAgainMisty"] = [
    "The cards haven't changed their mind, honey.",
    "Ask me again after the next moon, sweetheart.",
    "Hush now. I already told you no.",
    "The smoke hasn't turned. Neither have I.",
    "Be gentle with yourself, V. And drop it.",
]
D["RefuseAgainYoko"] = [
    "Still no. Get out of the queue.",
    "Asked and denied. Your credit is not that good.",
    "Same quote as before. Zero.",
    "Repeat customers get the same answer. No.",
    "Buy something or leave.",
]

D["BrokeViktor"] = [
    "That's {cost} eddies, V. I don't turn anyone away from a bed, but this is information.",
    "{cost}. Come back when your account has stitched itself up.",
    "You're short, kid. Even doctors have rent to pay. {cost}.",
    "Don't make that face. {cost} and you get your answer.",
    "I'd waive it if I could. {cost}, V.",
]
D["BrokeClaire"] = [
    "{cost} eddies, kid. You're short, so no.",
    "Cash on the bar. {cost}. Don't make me ask twice.",
    "I don't run a tab for news. {cost}.",
    "Empty pockets, closed mouth. {cost}.",
    "{cost}, V. Find it or find another bar.",
]
D["BrokeMisty"] = [
    "Oh honey, the cards say {cost} eddies, and your pockets say no.",
    "Energy is fair, sweetheart. {cost} for the reading.",
    "Come back when the money flows again. {cost}.",
    "I wouldn't ask, but my rent is the universe's idea. {cost}.",
    "{cost}, V. A small offering for the spirits.",
]
D["BrokeYoko"] = [
    "{cost} eddies. Your balance says no.",
    "Insufficient funds, V. {cost} or walk.",
    "Not a charity stall. {cost}.",
    "{cost}. Pay first, talk later.",
    "Chip empty? Then so is my patience. {cost}.",
]

D["NothingNewViktor"] = [
    "Nothing since last time, V. Quiet is good for a clinic.",
    "No new patients with new stories. I'd tell you.",
    "I've heard nothing worth your money. Rest, kid.",
    "Same noise as before. Nothing I'd call news.",
    "The waiting room has been dull. For once, that's a blessing.",
]
D["NothingNewClaire"] = [
    "Nothing new at the bar, kid. Order a drink.",
    "Same chatter as before. Nobody's paying for it.",
    "Quiet night. Mercs just drink and lie.",
    "I'd tell you if anything changed. It hasn't.",
    "Zip. Nada. Save your eddies.",
]
D["NothingNewMisty"] = [
    "The cards are the same as before, honey. Patience.",
    "The incense hasn't carried anything new. Not today.",
    "Quiet spirits, sweetheart. I'd tell you.",
    "Nothing has changed in the smoke. Breathe.",
    "The tower card stays put. No news.",
]
D["NothingNewYoko"] = [
    "Nothing new on my feed. Refresh later.",
    "No new data, V. Not billing you.",
    "Nobody's talking at my stall. Quiet shift.",
    "Same packets as before. Nothing.",
    "Zero updates. Buy a mod instead.",
]

D["QuietViktor"] = [
    "Quiet in the clinic, V. I'm not complaining.",
    "Nobody's come in bleeding with a story today.",
    "Nothing I've heard. Tea?",
    "Slow day. Good for everyone's health.",
    "Not a whisper, kid. Go easy.",
]
D["QuietClaire"] = [
    "Quiet one tonight, kid. Don't jinx it.",
    "Nobody's talking. Everybody's drinking.",
    "Nothing at the Afterlife. Weird, right?",
    "Dead night. Order something.",
    "Not a peep from the booths.",
]
D["QuietMisty"] = [
    "Peaceful smoke today, honey. No signs.",
    "The cards are sleeping, sweetheart.",
    "Nothing stirs. Enjoy the quiet while it lasts.",
    "No whispers today, V. Stay for tea.",
    "A calm tide in the city. Rare. Enjoy it.",
]
D["QuietYoko"] = [
    "Slow day. No data.",
    "Nothing from my sources, V.",
    "The street's gone quiet. No complaints.",
    "No rumours, no sales. Buy something.",
    "Zero chatter at the stall.",
]

D["NoLeadViktor"] = [
    "No one comes to mind, V. And I wouldn't point at them anyway.",
    "I hear no one's names. That's how I stay open.",
    "Nobody I could name. Come back with a bandage if you need one.",
    "Not a lead, kid. I only know pulse rates.",
    "I've nobody to give you, and I'd keep it quiet if I did.",
]
D["NoLeadClaire"] = [
    "Nobody to point you at, kid. Ask Wakako.",
    "No names tonight. Mercs keep it close.",
    "I don't have a name for the {gang}. Try again later.",
    "Nothing to sell. Drink up.",
    "Nobody talked. That's rare.",
]
D["NoLeadMisty"] = [
    "No name comes to me, honey. The spirits are quiet about the {gang}.",
    "The cards show no face for you, sweetheart.",
    "Nothing in the smoke. Try later.",
    "No one is calling to me today, V.",
    "The veil is thick on this one. Come back.",
]
D["NoLeadYoko"] = [
    "No names in my cache for the {gang}. Check back.",
    "Nothing to sell on them. Sorry, V.",
    "No fresh info on the {gang}. No charge.",
    "Data's empty. Come later.",
    "I've got nothing, V. Buy a charger.",
]

D["InfoWaitViktor"] = [
    "I gave you what I had today, V. Give a doctor a rest.",
    "That's all I can say today, kid. Come tomorrow.",
    "One answer a day. Doctor's orders.",
    "I've said too much already. Tomorrow.",
    "No more today, V. My head hurts.",
]
D["InfoWaitClaire"] = [
    "You've had your info today, kid. Come back tomorrow.",
    "One a day. Drink up.",
    "Done for today. I'm not a newsfeed.",
    "Already told you plenty. Scram.",
    "You're cut off, V. For the day.",
]
D["InfoWaitMisty"] = [
    "The cards need to rest, honey. Tomorrow.",
    "I gave you what the smoke gave me today.",
    "One reading a day, sweetheart.",
    "The spirits are tired. Come back later.",
    "Too many questions today, V. Breathe.",
]
D["InfoWaitYoko"] = [
    "Daily limit, V. Come back tomorrow.",
    "You already bought your share today.",
    "One lead a day. That's policy.",
    "Quota reached. Try tomorrow.",
    "Out of stock until tomorrow.",
]

D["LeadViktor"] = [
    "A {title} of the {gang}, called {nick}. Stitched one of theirs once. They sleep in {district}.",
    "{name}. {title}, {gang}. {district}. I never told you that.",
    "Look for {nick} in {district}. {title} with the {gang}. Be careful, kid.",
    "{nick} of the {gang}. {title}. They come through {district}. You didn't hear it from me.",
    "{name} is your {title}. {gang}. {district}. Don't get yourself killed, V.",
]
D["LeadClaire"] = [
    "{name}. {title} of the {gang}. {district}. You didn't hear it from me.",
    "{nick} runs the {gang} in {district}. {title}. Watch your back, kid.",
    "A {title}, {nick}. {gang}. Sleeps in {district}. That's it.",
    "{name}, {gang}. {title}. Try {district}.",
    "You want {nick}. {district}. {gang}. Don't say I sold it.",
]
D["LeadMisty"] = [
    "The cards show a {title}, honey. {nick} of the {gang}. Look to {district}.",
    "I see {name}. {gang}. {title}. The smoke says {district}.",
    "{nick}. The {gang}. A heavy aura in {district}. Be careful, sweetheart.",
    "A {title} walks {district}. {name}, {gang}. Go gently.",
    "The spirits name {nick}, {title} of the {gang}. {district}.",
]
D["LeadYoko"] = [
    "{name}. {title}. {gang}. Active in {district}. Chip sent.",
    "{nick} of the {gang}. {title}. Location: {district}.",
    "Target: {name}. {gang}, {title}. Last seen {district}.",
    "{title} {nick}. {gang}. {district}. We're done.",
    "{name}. {gang}. {district}. {title}. Payment received.",
]

D["MemThreatenedViktor"] = [
    "You frightened me last time, V. I won't hold it against you, but I'll watch your hands.",
    "That wasn't kind, kid. Still, I treat everyone. Speak.",
    "I remember the gun. I'm still here to patch you.",
    "Keep your voice down. This is a clinic.",
    "I forgive. I don't forget. Go on.",
]
D["MemThreatenedClaire"] = [
    "You threatened me once, V. Try it again and you're barred.",
    "Hands on the counter, kid. Where I can see them.",
    "I remember what you did. Order or leave.",
    "Keep the iron holstered in my bar.",
    "I haven't forgotten. Make it quick.",
]
D["MemThreatenedMisty"] = [
    "You frightened me last time, honey. The incense is still shaking.",
    "Be gentle, V. My aura hasn't recovered.",
    "I remember the shadow you cast. Speak softly.",
    "The cards warned me about you. Ask.",
    "Don't scare me again, sweetheart. Please.",
]
D["MemThreatenedYoko"] = [
    "You pulled a gun on me. I logged it, V.",
    "Keep your hands on the counter and your mouth civil.",
    "I remember the threat. Make it short.",
    "My cameras remember you. Be quick.",
    "One more scare and you're banned.",
]

D["MemWaryViktor"] = [
    "Easy, kid. You've got everyone on edge. Sit and breathe.",
    "I hear whispers about you, V. Be careful who you scare.",
    "The streets are afraid of you. I'm just tired.",
    "Everyone talks about you in my waiting room. Not kindly.",
    "Whatever they say about you, I'll treat the wounds. Speak.",
]
D["MemWaryClaire"] = [
    "People watch you walk in, V. Make it quick.",
    "The whole bar went quiet when you came in. Ask.",
    "You've got the room nervous, kid. Be brief.",
    "Heads turned when you walked in. I'll answer fast.",
    "Careful what you say. Everyone's listening.",
]
D["MemWaryMisty"] = [
    "Your aura is heavy, honey. People are afraid. I'm only a little.",
    "The smoke trembles when you come near, V.",
    "People whisper your name, sweetheart. Ask softly.",
    "I feel you before I see you. Go on.",
    "You've scared quite a few, V. I'll still listen.",
]
D["MemWaryYoko"] = [
    "Customers talk about you, V. Make it quick.",
    "I'm told you're trouble. Pay first.",
    "Everyone's nervous. Be brief.",
    "Your rep is loud. Ask and leave.",
    "I'll answer. Don't touch the merchandise.",
]

D["MemHelpedViktor"] = [
    "I haven't forgotten what you did for me, V. Ask away.",
    "You helped me when no one would. That counts.",
    "For you, the clinic's door is open. Always.",
    "You did right by me, kid. Ask.",
    "Thanks again for last time, V. Sit down.",
]
D["MemHelpedClaire"] = [
    "You did me a favour once, kid. I don't forget. Ask.",
    "For you, V, the first one's on me.",
    "I owe you, kid. Don't make me regret it.",
    "You helped. I remember. What do you need?",
    "Good to see you. Drink's on the house.",
]
D["MemHelpedMisty"] = [
    "You were kind to me, honey. The cards remember.",
    "Dear V. The universe returns what you give. Ask.",
    "I see a warm light around you. Sit.",
    "You helped me. I'll help you. Ask, sweetheart.",
    "Bless you for last time. What do you need?",
]
D["MemHelpedYoko"] = [
    "You helped me. I log favours, V. Ask.",
    "Customer goodwill: high. Speak.",
    "I remember the favour. Fast service for you.",
    "You came through once. I'll answer straight.",
    "Preferred client. Ask.",
]

D["MemFriendViktor"] = [
    "Good to see you, V. Come in, I'll put the kettle on.",
    "A friendly face, kid. How are you holding up?",
    "You look tired. Sit, ask, I'm listening.",
    "V. Always a pleasure. What's on your mind?",
    "You're welcome here anytime. Ask.",
]
D["MemFriendClaire"] = [
    "V. Good to see you, kid. What's the word?",
    "Pull up a stool. What do you need?",
    "Back again, V. Glad you're still breathing.",
    "You're one of the good ones. Ask.",
    "Hey, kid. Quiet night. Speak.",
]
D["MemFriendMisty"] = [
    "V, sweetheart! Sit, sit. Ask whatever you like.",
    "My favourite visitor. What do the cards say today?",
    "Good to see you, honey. Take some tea.",
    "A warm aura walks in. Welcome back.",
    "Come in, V. What can I read for you?",
]
D["MemFriendYoko"] = [
    "V. Welcome back. What do you need?",
    "A regular. Good. Ask.",
    "Good to see you, V. Priority service.",
    "Back again. Speak.",
    "Friendly face. Let's talk.",
]

D["MemFondViktor"] = [
    "V. I hoped you'd stop by. Sit with me a moment.",
    "You always make the clinic feel less empty, kid.",
    "I worry about you, V. Come in. Ask.",
    "I'm always glad to see you. What do you need?",
    "Come in, V. For you, I always have time.",
]
D["MemFondClaire"] = [
    "V. I was hoping you'd come by. Drink?",
    "You make this place more bearable, kid. What do you need?",
    "I'll always make time for you, V.",
    "There you are. I was starting to worry.",
    "Pull a stool. Tonight, I'm all ears.",
]
D["MemFondMisty"] = [
    "Oh, V, my heart brightens. Come in, honey.",
    "The cards said you'd come. I'm so glad.",
    "Sit close, sweetheart. I've missed you.",
    "You make the incense smell sweeter. Ask.",
    "For you, I'd read the stars all night.",
]
D["MemFondYoko"] = [
    "V. I wondered when you'd drop by. Ask.",
    "You're the best part of my day. Speak.",
    "I'll make time for you. Always.",
    "Glad you came. What do you need?",
    "For you, a discount on talk. Go.",
]

D["NewsIntroViktor"] = [
    "I don't gossip, but patients talk on the table. ",
    "Between stitches, here's what I heard. ",
    "Off the record, kid. ",
    "I shouldn't say, but you're a friend. ",
    "Listen, and then forget I said it. ",
]
D["NewsIntroClaire"] = [
    "Here's what the booths are saying. ",
    "I hear everything, kid. Here you go. ",
    "Straight from the bar. ",
    "Mercs talk loud when they drink. ",
    "Don't repeat it. ",
]
D["NewsIntroMisty"] = [
    "The smoke whispered this to me, honey. ",
    "Listen, sweetheart, the cards say this. ",
    "The spirits have news. ",
    "A little bird, or maybe the incense, told me. ",
    "Hush and listen. ",
]
D["NewsIntroYoko"] = [
    "Data's in. ",
    "From my sources. ",
    "Here's the feed. ",
    "Packet received. ",
    "Clean info, V. ",
]
D["RumourVViktor"] = [
    "They're talking about what you did to the {gang}. I only stitch the aftermath.",
    "Word came in with a patient, V: you gave the {gang} a bad week.",
    "I'm told you hurt the {gang}. Please be careful, kid.",
    "The {gang} are sore about you. I heard it from a bleeding ganger.",
    "People say you're what's wrong with the {gang} lately.",
]
D["RumourVClaire"] = [
    "The {gang} are all over the Afterlife with your name in their mouths, kid.",
    "Word is you wrecked the {gang}. Nice work, but watch your back.",
    "The booths say you hit the {gang} hard.",
    "Everyone's whispering about you and the {gang}.",
    "You bruised the {gang}. They'll drink to forget it.",
]
D["RumourVMisty"] = [
    "The cards say you troubled the {gang}, honey. Their shadows are angry.",
    "A dark ripple around the {gang}. It points at you, V.",
    "The spirits tell me you've been busy with the {gang}.",
    "The {gang} feel pain. It has your name on it.",
    "You wounded the {gang}, sweetheart. Their auras are heavy.",
]
D["RumourVYoko"] = [
    "Chatter says you ruined the {gang}. Good for my sales.",
    "The {gang} are buying armour because of you, V.",
    "Feed says you hurt the {gang}. Be careful.",
    "The {gang} traffic is angry. About you.",
    "Rumour logged: V hit the {gang}.",
]

# ---- fixers (owner 20:55): when V hurts a gang's enemy, the gang goes to the fixer of V's district and the fixer texts the lead ----
# {gang} the faction that wants the job done, {other} the faction the target belongs to, {title} {nick} {name} the target,
# {cost} the reward for taking them down. The lead itself is always in V's Leads (CONTACTS). One pool per fixer; the fixer is
# picked from the district V is in (Core/Street.reds RNFixer): Regina Watson, Wakako Westbrook, Padre Heywood, Dino City
# Center, El Capitan Santo Domingo, Mr. Hands Pacifica and Dogtown, Dakota the Badlands, Rogue anywhere else.
D["FixerRegina"] = [
    "V, Regina. The {gang} came to me about the {other}. {title} {nick}, ready for you in your Leads. {cost} eddies when it's done.",
    "Got a quiet job off the {gang}. Their problem is {name} of the {other}. {cost} eddies on delivery. Don't make me regret the intro.",
    "Short version: the {gang} want {nick} gone. {cost} eddies, details in your Leads. You're good at this, V.",
    "Regina here. You've been thinning out the {other}, and the {gang} noticed. {title} {nick} is yours if you want it. {cost} eddies.",
    "Don't thank me, thank the {gang}. {nick} of the {other}, {cost} eddies, and it's in your Leads. Be careful, choom.",
    "A client wants {name} off the board. {gang}, polite and well funded. {cost}. I took my cut already.",
    "I vouched for you to the {gang}, V. Don't make a liar out of me. Target: {nick}, {other}. {cost} eddies.",
    "Watson runs on favours. The {gang} owe me, now you're owed. {title} {nick}, {cost} eddies, Leads tab.",
]
D["FixerWakako"] = [
    "V. The {gang} visited me at the parlour and spoke softly. They wish {nick} of the {other} removed. {cost} eddies, by your Leads.",
    "Business is patience, V. The {gang} asked politely about {name}, a {title} of the {other}. {cost} eddies. Do not shame me.",
    "I have a favour from the {gang}, and they have a problem: {nick}. The reward is {cost}. Details in your Leads.",
    "You have impressed the {gang}, and impressing the right people is a skill. {title} {nick}, {cost} eddies.",
    "Tea was served and a request was made. {name} of the {other} is the subject. {cost} eddies for your trouble.",
    "The {gang} spoke well of you. I will say the same, provided you finish this. {nick}, {other}, {cost} eddies.",
    "Honour among thieves is a short list, V. The {gang} are on it today. {title} {nick}, in your Leads, {cost} eddies.",
    "A small matter between the {gang} and the {other}. {nick} is the matter. {cost} eddies on completion.",
]
D["FixerPadre"] = [
    "Hijo, the {gang} came to confession and left a request: {title} {nick} of the {other}. {cost} eddies, and a clean conscience for me.",
    "Bless you, V. The {gang} have a cross to bear called {nick}. {cost} eddies if you lift it. Details in your Leads.",
    "The Lord works in mysterious ways, and today through the {gang}. {name}, {other}. {cost} eddies. Don't be late.",
    "Heywood remembers its friends. The {gang} want {nick} gone, and I told them you could do it. {cost} eddies.",
    "I don't judge, V. I broker. The {gang} would like {title} {nick} put to rest. {cost} eddies, your Leads.",
    "A prayer and a payment, my friend: {cost} eddies for {name} of the {other}. The {gang} insist.",
    "The {gang} asked for a miracle. I offered you instead. {nick}, {other}, {cost} eddies, in your Leads.",
    "Go with God, V. And go to {nick}. The {gang} pay {cost} eddies for the trouble.",
]
D["FixerDino"] = [
    "V, friend. The {gang} have a little problem called {nick}. Discreet, profitable: {cost} eddies. It's in your Leads.",
    "Pleasure doing business, as ever. A client from the {gang} needs {title} {name} of the {other} removed. {cost} eddies, no fuss.",
    "Between us, the {gang} are generous this week. {nick} of the {other}, {cost} eddies. Do keep it classy.",
    "I said you were the best, V. The {gang} agreed. {title} {nick}, {cost} eddies, details in your Leads.",
    "A word to the wise: the {gang} pay well and quickly. {nick}, {other}, {cost}. Drinks are on me after.",
    "Downtown has its quiet requests, V. This one is {name} of the {other}. The {gang} offer {cost} eddies.",
    "The {gang} came to my bar and asked for the right hands. I gave them yours. {nick}, {cost} eddies.",
    "Tidy work, tidy pay. {title} {nick} of the {other} for {cost} eddies. The {gang} thank you in advance.",
]
D["FixerCapitan"] = [
    "Soldado, the {gang} came to my table. They want {title} {nick} of the {other} gone. {cost} eddies. It's in your Leads.",
    "Santo Domingo looks after its friends. The {gang} want {name} removed, and I said you would. {cost} eddies.",
    "A job from the {gang}, V. The target is {nick}, {other}. Do it clean, do it quick. {cost} eddies.",
    "You fight well. The {gang} noticed, and so did I. {title} {nick}. Pay: {cost} eddies. Don't disappoint me.",
    "The barrio runs on honour. The {gang} ask, you deliver: {nick} of the {other}, {cost} eddies.",
    "I led soldiers once. I know a good one. The {gang} need {name} gone. {cost} eddies, Leads tab.",
    "No speeches, V. {gang} want {nick} of the {other} down. {cost} eddies. Come back alive.",
    "A favour for the {gang}, a payment for you. {title} {nick}. {cost} eddies. Santo Domingo remembers.",
]
D["FixerHands"] = [
    "Hands. The {gang} want {nick} of the {other} gone. {cost} eddies. In your Leads. Don't talk about it.",
    "Job. {title} {name}, {other}. Client: {gang}. Pay: {cost} eddies. No questions.",
    "You hurt the {other}. The {gang} approve. {nick} is next. {cost}. Done by morning, if possible.",
    "Short message. {nick}, {other}. {gang} pay {cost} eddies. Leads tab. That's all.",
    "Clean work, V. {title} {nick} of the {other}. {cost} eddies from the {gang}. Move.",
    "The {gang} asked. I said yes. {name}. {cost}. Don't make me chase you.",
    "I don't do chatter. {nick} of the {other}. {cost} eddies. Check your Leads.",
    "Pacifica has no time for long messages. Target: {title} {nick}. Pay: {cost}. Client: {gang}.",
]
D["FixerDakota"] = [
    "Hey kid. The {gang} wandered into my garage asking about {nick} of the {other}. {cost} eddies. Your Leads has the rest.",
    "Got a job off the {gang}. Target: {title} {name}, {other}. Pay's {cost}. Drive safe, V.",
    "Badlands doesn't gossip, but the {gang} do. They want {nick} gone. {cost} eddies, details in your Leads.",
    "You've been rough on the {other} lately. The {gang} like that. {title} {nick}. {cost} eddies. Run fast.",
    "Heard the engine of your reputation from here, V. The {gang} have a job: {nick}, {other}. {cost}.",
    "Out in the dust we pay in eddies and favours. This is both: {name} of the {other}, {cost} for the {gang}.",
    "No frills, V. {gang} want {nick} of the {other} down. {cost} eddies. Don't kill the tyre.",
    "The {gang} left a message. I'm just the garage. {title} {nick}, {cost} eddies, in your Leads.",
]
D["FixerRogue"] = [
    "V. Rogue. The {gang} asked for you by name. {title} {nick} of the {other}. {cost} eddies. Leads tab. Don't screw it up.",
    "I don't hand out favours, V. The {gang} want {name} gone, and you're good. {cost} eddies.",
    "You're making noise, kid. The {gang} liked it. Target: {nick}, {other}. {cost} eddies.",
    "Take this one, V. {title} {nick}, {other}. {gang} pay {cost}. I'll know if you talk.",
    "Rogue here. The {gang} are paying {cost} eddies for {name} of the {other}. Your Leads has the rest.",
    "Night City bleeds, V. The {gang} want it to bleed {other}. {nick}. {cost} eddies.",
    "Don't thank me. The {gang} wanted a professional. {title} {nick}, {cost} eddies.",
    "A client, a target, a price: {gang}, {nick} of the {other}, {cost} eddies. Check your Leads and keep your mouth shut.",
]

# ---- fixers on heat stages (owner 23:03): when a gang's heat moves to another stage (grey, green, blue, purple, gold),
# the fixer who knows that gang texts V. HeatUp<n> is the pool for rising into stage n (1 green .. 4 gold), HeatDown<n>
# for cooling into stage n (3 purple .. 0 grey). Urgency rises with the stage. {gang} is the faction.
# Keep the pools in this order (fixer by fixer, Up1..Up4 then Down0..Down3): gendialogue.py checks it.
HEAT = {}
HEAT["Regina"] = {
    "Up1": [
        "V, Regina. The {gang} have started saying your name. Nothing to lose sleep over yet, just keep it in mind.",
        "Heads up, choom. The {gang} noticed you. Small fry for now, but word gets around Watson fast.",
        "Your name came up with the {gang} today. Only in passing. Let's keep it that way, alright?",
    ],
    "Up2": [
        "V, the {gang} are paying real attention now. Their sergeants are on the street. Watch where you park.",
        "Regina again. The {gang} have moved you from gossip to business. Their ranked boys are out looking.",
        "Not a scolding, just a fact: the {gang} are sore at you, and it shows. Keep your eyes open, choom.",
    ],
    "Up3": [
        "V, listen to me. The {gang} have their lieutenants on your trail. This is no longer a nuisance, it's a hunt.",
        "I'm getting calls about you from the {gang}, and they're not friendly. Lie low or go in armed. Your call.",
        "The {gang} are mobilising, V. I've seen this before, and it ends with somebody in a bodybag. Don't let it be you.",
    ],
    "Up4": [
        "V, the {gang} top brass want you personally. I can't fix this with a phone call. Get somewhere safe. Now.",
        "Regina. This is bad. The {gang} are throwing everything they have at you. Don't trust anyone today.",
        "I've buried mercs for less than what the {gang} are planning for you. Please, V, think before your next move.",
    ],
    "Down3": [
        "The {gang} have pulled their top people back. Still hot, V, but they're not storming the gates anymore.",
        "Good news, sort of. The {gang} bosses have stepped back. Their lieutenants still want you, so stay sharp.",
        "Breathe, V. The {gang} have stopped going all in. Don't mistake that for forgiveness.",
    ],
    "Down2": [
        "The {gang} lieutenants have gone home. You're still on their list, but lower down. Keep it there.",
        "Better, V. The {gang} are cooling. A few sergeants still talk about you. Let them run out of breath.",
        "Things are calmer with the {gang}. Not calm. Calmer. I'll take it.",
    ],
    "Down1": [
        "The {gang} have mostly moved on, V. A grumble here and there. Nothing a smart merc can't handle.",
        "Good work keeping your head down. The {gang} barely mention you now.",
        "Regina here. The {gang} have other problems this week. You're old news. Stay old news.",
    ],
    "Down0": [
        "V, the {gang} have dropped it. Clean slate, as clean as Night City gets. Don't make me regret saying so.",
        "Nobody in the {gang} is asking about you anymore. Enjoy the quiet, choom.",
        "All clear with the {gang}. Whatever you did, it worked. Treat yourself to a decent meal.",
    ],
}
HEAT["Wakako"] = {
    "Up1": [
        "V. The {gang} have begun to whisper your name. Whispers are cheap. Make sure they stay cheap.",
        "A small thing, V. The {gang} noticed you. In Westbrook, being noticed is the first step of many.",
        "The {gang} spoke of you over tea. Mildly. I thought you should know.",
    ],
    "Up2": [
        "V. The {gang} no longer whisper. Their ranked men are asking questions in my district. Be discreet.",
        "Your reputation has reached the {gang} sergeants. Reputation is a blade, V. Mind which end you hold.",
        "The {gang} are irritated with you. Irritation is how wars begin in Japantown.",
    ],
    "Up3": [
        "V. The {gang} lieutenants are hunting you. I have seen them clean their weapons. This is not a game.",
        "Foolish child. The {gang} are moving against you in earnest. Withdraw, or be ready.",
        "The {gang} have stopped being polite. Their lieutenants have your face. Take care where you eat.",
    ],
    "Up4": [
        "V. The {gang} elders have named you their enemy. I cannot protect you from this. Nobody can.",
        "Listen carefully. The {gang} are sending their best. If you have a safe place, go there and stay.",
        "Even I am nervous, V. The {gang} want your head on a shelf. Do not give it to them.",
    ],
    "Down3": [
        "The {gang} elders have stepped back from your affair. Their lieutenants have not. Patience, V.",
        "The worst has passed with the {gang}. The danger has not. Do not celebrate.",
        "The {gang} have lowered their voices. Only slightly. Remain careful.",
    ],
    "Down2": [
        "The {gang} lieutenants have other concerns now. You remain an irritation. A smaller one.",
        "The {gang} are cooling, V. Good. Keep your hands where they can see them.",
        "Less noise from the {gang} today. Silence is earned slowly. Continue.",
    ],
    "Down1": [
        "The {gang} barely speak of you now. You learn, V. Slowly, but you learn.",
        "Only a few of the {gang} still grumble your name. That is the natural state of Night City.",
        "The {gang} have found other things to hate. Be grateful, and quiet.",
    ],
    "Down0": [
        "The {gang} have let the matter rest. Honour is satisfied, for now. Do not wake it.",
        "V. The {gang} no longer care about you. This is the best outcome in Westbrook.",
        "It is finished with the {gang}. A wise merc would keep it that way.",
    ],
}
HEAT["Padre"] = {
    "Up1": [
        "Hijo, the {gang} have started asking about you. Small sins get noticed in Heywood. Be careful.",
        "A word in your ear, V. The {gang} know your name now. Only your name. Keep it that way.",
        "The {gang} mentioned you after Mass. Nothing serious. Light a candle anyway.",
    ],
    "Up2": [
        "V, the {gang} are angry with you now. Their ranked boys walk my streets with your picture. Go with care.",
        "Mijo, the {gang} have moved you up their list. Not to the top, but high enough to worry an old man.",
        "The {gang} have made you their business. In Heywood, that is how trouble is born.",
    ],
    "Up3": [
        "V, I have prayed for men in your position. The {gang} lieutenants want you. Do not test the Lord's patience.",
        "Hijo, listen. The {gang} are gathering. This is a hunt, and you are the deer. Be smarter than the hunters.",
        "The {gang} have stopped talking and started loading. I would rather marry you than bury you, V.",
    ],
    "Up4": [
        "Madre de Dios, V. The {gang} leaders want you dead. Not hurt. Dead. Find a church, or a fortress.",
        "I have heard confessions from men the {gang} hunted like this. Few of them came back to confess again.",
        "V, this is the worst I have seen. The {gang} have no mercy left for you. Please, hide.",
    ],
    "Down3": [
        "The {gang} leaders have put down their swords, V. The lieutenants still sharpen theirs. Stay humble.",
        "Thank God, the worst has passed with the {gang}. Do not tempt it back.",
        "The {gang} have stepped back from the edge. Walk away from it too, hijo.",
    ],
    "Down2": [
        "The {gang} are cooling. A little penance goes a long way in Heywood, V.",
        "The {gang} lieutenants have gone quiet. Their sergeants still grumble. Let them.",
        "Things are better with the {gang}, mijo. Not good. Better.",
    ],
    "Down1": [
        "The {gang} barely mention you now. Heywood forgets quickly when you let it.",
        "Go in peace, V. The {gang} have bigger worries than you this week.",
        "Only a few of the {gang} still curse your name. That is just Heywood saying hello.",
    ],
    "Down0": [
        "The {gang} have forgiven, or forgotten. Either way, you are free. Do not waste it, hijo.",
        "Your slate is clean with the {gang}. That is a gift, V. Treat it like one.",
        "Peace with the {gang}. Come by the church sometime and say thank you. To Him, not me.",
    ],
}
HEAT["Dino"] = {
    "Up1": [
        "V, friend. The {gang} have started dropping your name at my bar. Harmless, so far. Just so you know.",
        "A little birdie from the {gang} mentioned you. Nothing alarming. Keep it classy.",
        "You're becoming a topic with the {gang}, V. A minor one. Minor is good for business.",
    ],
    "Up2": [
        "The {gang} are less amused with you now, V. Their ranked people are asking around downtown.",
        "Friendly advice: the {gang} sergeants have your description. Maybe skip the nicer bars for a while.",
        "V, the {gang} are taking you seriously. That's flattering, and dangerous. Mostly dangerous.",
    ],
    "Up3": [
        "V, the {gang} lieutenants have opened a tab with your name on it. They intend to collect.",
        "I don't like what I'm hearing. The {gang} are out for you, properly. Watch every door.",
        "The {gang} have stopped negotiating, V. In my experience that's the last step before something ugly.",
    ],
    "Up4": [
        "V, I'll be blunt for once. The {gang} leadership wants you gone. Not a good week to be you.",
        "The {gang} are spending serious money on your head. I can't smooth this over with a drink.",
        "Get out of sight, friend. The {gang} are coming with everything, and I'd hate to lose a client.",
    ],
    "Down3": [
        "The {gang} bosses have stepped back, V. Their lieutenants haven't. A partial victory.",
        "Some relief: the {gang} have stopped throwing everything at you. Still plenty left, mind.",
        "The {gang} are reconsidering. Reconsidering is not forgiving, V.",
    ],
    "Down2": [
        "The {gang} are cooling off, V. Good. Let's keep the drinks on ice, not you.",
        "Better news from the {gang}. Their lieutenants have found other targets. Nothing personal, I'm sure.",
        "The {gang} have downgraded you, V. From threat to nuisance. Congratulations, in a way.",
    ],
    "Down1": [
        "The {gang} have nearly forgotten you. Nearly. A quiet week does wonders.",
        "V, the {gang} rarely bring you up anymore. That's how I like my clients: unremarkable.",
        "Only the odd grumble from the {gang} now. Business as usual.",
    ],
    "Down0": [
        "All square with the {gang}, V. Drinks are on me next time you're downtown.",
        "The {gang} have closed the book on you. Clean, discreet, profitable. My favourite kind of ending.",
        "Nobody in the {gang} cares about you now. Enjoy the anonymity, friend.",
    ],
}
HEAT["Capitan"] = {
    "Up1": [
        "Soldado, the {gang} know your name. Just your name. Keep your boots clean and it stays that way.",
        "Report from Santo Domingo: the {gang} have noticed you. Low priority. Stay alert.",
        "The {gang} are talking about you, V. Talk is cheap. Bullets are not. Remember that.",
    ],
    "Up2": [
        "V, the {gang} have moved you up their target list. Ranked fighters are on patrol. Check your corners.",
        "The {gang} are organising, soldado. Not an army yet. A squad. Treat it like one.",
        "Intelligence says the {gang} are irritated with you. Irritated men make mistakes. So do you.",
    ],
    "Up3": [
        "V, the {gang} lieutenants are hunting you. This is a combat situation now. Act like it.",
        "The {gang} have deployed their officers against you. Pick your ground, or they will pick it for you.",
        "Soldado, I have seen this before. The {gang} are mobilising. Do not walk into an ambush.",
    ],
    "Up4": [
        "Full alert, V. The {gang} command wants you dead. Fall back to a safe position. That is an order.",
        "The {gang} are committing everything. This is war, soldado. Survive first, win later.",
        "I lost good people to odds like these. The {gang} leadership has your name. Do not be a hero.",
    ],
    "Down3": [
        "The {gang} command has stood down. Their officers have not. Hold your position, V.",
        "Partial ceasefire with the {gang}. Do not drop your guard, soldado.",
        "The {gang} have pulled back their heavy hitters. The fight is not over.",
    ],
    "Down2": [
        "The {gang} officers have withdrawn. Patrols remain. Keep moving, V.",
        "Pressure from the {gang} is dropping. Good discipline, soldado.",
        "The {gang} have scaled back. Stay off their streets a while longer.",
    ],
    "Down1": [
        "The {gang} have almost lost interest. Almost. Maintain discipline, V.",
        "Low threat from the {gang} now. A few hotheads, nothing more.",
        "The {gang} are looking elsewhere. Use the quiet to resupply.",
    ],
    "Down0": [
        "Stand down, soldado. The {gang} have dropped it. Santo Domingo is quiet again.",
        "Mission complete. The {gang} no longer care about you. Rest while you can.",
        "All clear with the {gang}. Good work, V. Do not make me write a new report.",
    ],
}
HEAT["Hands"] = {
    "Up1": [
        "Hands. The {gang} know your name now. Only that. Keep it that way.",
        "Note: the {gang} mentioned you. Low interest. Stay unremarkable.",
        "The {gang} are curious about you. Curiosity fades. Let it.",
    ],
    "Up2": [
        "The {gang} are watching you, V. Ranked people, not kids. Change your routes.",
        "Hands. The {gang} have you on a list. Not the top. Close enough.",
        "The {gang} sergeants are asking about you in Pacifica. Don't be found easily.",
    ],
    "Up3": [
        "The {gang} lieutenants are on you. Serious. Move carefully.",
        "Hands. The {gang} want you. Officers, weapons, the works. Don't sleep in the same place twice.",
        "The {gang} have stopped watching and started hunting. Plan accordingly.",
    ],
    "Up4": [
        "The {gang} leadership wants you dead, V. All of them. Disappear for a while.",
        "Hands. Worst case. The {gang} are coming with everything. Get out of sight.",
        "I don't warn people often. The {gang} want your head. This is me warning you.",
    ],
    "Down3": [
        "The {gang} leaders have backed off. Their officers haven't. Stay careful.",
        "Less pressure from the {gang}. Still pressure. Don't relax.",
        "The {gang} have pulled their heavy hitters. Use the gap.",
    ],
    "Down2": [
        "The {gang} lieutenants have moved on. Sergeants still look. Stay quiet.",
        "Hands. The {gang} are cooling. Keep it that way.",
        "The {gang} have downgraded you. Noted.",
    ],
    "Down1": [
        "The {gang} barely care now. Good.",
        "Hands. Minimal interest from the {gang}. Stay boring.",
        "The {gang} have other targets. You're not one of them today.",
    ],
    "Down0": [
        "The {gang} have dropped it. Clean slate. Don't waste it.",
        "Hands. Nothing from the {gang} about you anymore. That's how I like it.",
        "All clear with the {gang}. Carry on.",
    ],
}
HEAT["Dakota"] = {
    "Up1": [
        "Hey kid. The {gang} have heard of you. Nothing to rev your engine about. Just keep an eye on the mirrors.",
        "Dakota. The {gang} said your name round a campfire. Doesn't mean much. Yet.",
        "Word from the road: the {gang} know who you are. Drive normal and they'll forget.",
    ],
    "Up2": [
        "Kid, the {gang} are paying attention now. Their ranked riders are out. Don't go cruising alone.",
        "The {gang} have got you on their list, V. Not the top. Still a list I wouldn't want to be on.",
        "Dakota here. The {gang} are getting grumpy about you. Grumpy out here means armed.",
    ],
    "Up3": [
        "V, the {gang} lieutenants are hunting. Real hunting. Keep the tank full and the doors locked.",
        "Kid, I've seen dust clouds like this before. The {gang} are coming for you. Pick your roads careful.",
        "The {gang} are mad, V. Properly mad. Don't stop for hitchhikers this week.",
    ],
    "Up4": [
        "V, the {gang} bosses want you buried in the dust. Get off the road and get somewhere safe. Now.",
        "Kid, this is as bad as it gets. The {gang} are throwing everything at you. Run, and don't look back.",
        "I've towed what's left of folks the {gang} hated this much. Don't make me tow you.",
    ],
    "Down3": [
        "The {gang} bosses have eased off, kid. Their lieutenants still want a piece. Keep driving.",
        "A little better with the {gang}. Not much. Stay off the main roads.",
        "The {gang} stopped going all out on you. Don't push your luck.",
    ],
    "Down2": [
        "The {gang} are cooling, kid. Only the sergeants still grumble.",
        "Dakota. Things are calmer with the {gang}. Calm like a dust storm passing. Mostly passed.",
        "The {gang} lieutenants have gone back to their own business. Good.",
    ],
    "Down1": [
        "The {gang} barely mention you now, kid. That's the best you get out here.",
        "Quiet on the road with the {gang}. Enjoy the drive.",
        "Only a few of the {gang} still care. Most have moved on.",
    ],
    "Down0": [
        "The {gang} have let it go, kid. Open road. Don't wreck it.",
        "All clear with the {gang}, V. Come by the garage. Coffee's terrible but free.",
        "Nobody in the {gang} is looking for you now. Breathe easy, kid.",
    ],
}
HEAT["Rogue"] = {
    "Up1": [
        "Rogue. The {gang} know your name. Don't get excited, they know a lot of names.",
        "Small thing, V. The {gang} noticed you. Keep it small.",
        "The {gang} are talking about you. Talk is fine. Don't give them a reason to do more.",
    ],
    "Up2": [
        "V. The {gang} are sending ranked people your way. Be smart, or be quick.",
        "The {gang} have taken an interest. Not a healthy one. Watch your back.",
        "Rogue. The {gang} are annoyed with you. In this city, annoyed people carry guns.",
    ],
    "Up3": [
        "V, the {gang} lieutenants are hunting you. I've seen legends die like this. Don't join them.",
        "The {gang} want you, and they've put real people on it. Get your gear in order.",
        "Rogue. You've got the {gang} riled. If you're going to fight, fight smart. If not, disappear.",
    ],
    "Up4": [
        "V. The {gang} leadership wants you dead. I've watched better mercs than you die this way. Go to ground.",
        "This is serious, kid. The {gang} are coming with everything. Don't walk into the Afterlife looking for help.",
        "The {gang} top people have your name. Make your next move count, or make it your last.",
    ],
    "Down3": [
        "The {gang} bosses have stepped back. Don't thank me. Thank luck, and stay careful.",
        "Less heat from the {gang}. Still enough to burn you.",
        "Rogue. The {gang} have eased off the throttle. Not off the road.",
    ],
    "Down2": [
        "The {gang} are cooling. Good. Keep your head down.",
        "Rogue. The {gang} lieutenants have moved on. You're a footnote now.",
        "The {gang} have bigger problems than you. Keep it that way.",
    ],
    "Down1": [
        "The {gang} barely remember you. That's the merc dream, V.",
        "Rogue. The {gang} are bored of you. Stay boring.",
        "Hardly a peep from the {gang}. Enjoy it while it lasts.",
    ],
    "Down0": [
        "The {gang} have let it go. Don't make me watch you start it again.",
        "Clean slate with the {gang}, V. Rare in this city.",
        "Rogue. The {gang} are done with you. Lucky.",
    ],
}
MORE = {
    "Up1": [
        "Regina. Somebody in the {gang} asked who you are. Small question, but questions grow up into problems.",
        "The {gang} have a new name on the wall, V. Yours. Written small, so far.",
        "Just keeping you in the loop, choom: the {gang} are curious about you. Curious is fine. Annoyed is not.",
        "Watson grapevine says the {gang} clocked you. Probably nothing. I still like to know these things first.",
        "You're on the {gang} radar now, V. A little blip. Don't turn it into a big one.",
    ],
    "Up2": [
        "V, the {gang} have their sergeants asking about you in the noodle bars. That means organised, not angry kids.",
        "Choom, the {gang} are taking you seriously now. I'd vary your routes for a while.",
        "I had a {gang} sergeant ask me where you sleep. I didn't tell him. Others might.",
        "The {gang} are past grumbling, V. They've started making plans. Check your six.",
        "You've made the {gang} list of people to deal with. Not at the top. Not at the bottom either.",
    ],
    "Up3": [
        "V, the {gang} lieutenants have your picture. I've seen it. It's not a flattering one.",
        "Listen, choom. The {gang} are moving real muscle against you. Stock up on med kits.",
        "I've cancelled a gig for you because the {gang} are watching the drop. That's how hot it is.",
        "The {gang} are hunting you in earnest now, V. I want you alive for the next job. Act like it.",
        "This is the part where smart mercs lie low. The {gang} have lieutenants on your trail.",
    ],
    "Up4": [
        "V, the {gang} bosses are offering serious eddies for you. I've had three calls already. Get out of sight.",
        "Regina. I'm not joking now. The {gang} leadership wants you dead. Don't come by the usual places.",
        "Every {gang} gun in the city has your name on it tonight, V. Find a hole and stay in it.",
        "Choom, I've seen the {gang} go all in before. Nobody walks away clean. Be the exception, please.",
        "The {gang} heads have made you personal. Personal is the worst kind. Watch every corner.",
    ],
    "Down3": [
        "The {gang} bosses have stopped paying for your head, V. Their lieutenants would still do it for free.",
        "Slightly better news: the {gang} have scaled back from all-out. Still too hot for my liking.",
        "The {gang} have taken the bounty off the top shelf, V. It's still on the shelf, though.",
        "Regina. The {gang} have calmed down a notch. One notch. Don't spend it all at once.",
        "You can stop sleeping in your boots, V. Maybe. The {gang} have pulled back their heavy hitters.",
    ],
    "Down2": [
        "The {gang} have downgraded you to a nuisance, choom. I'll take it.",
        "Their lieutenants have found other things to do. The {gang} still grumble, but that's all.",
        "Better week, V. The {gang} sergeants mention you less. Let's keep it trending down.",
        "The {gang} have cooled off. Not forgotten, but cooled. Keep your nose clean.",
        "Regina. The {gang} are busy with someone else. Good time to finish my jobs, not theirs.",
    ],
    "Down1": [
        "You're a footnote to the {gang} now, V. Footnotes live longer.",
        "The {gang} only bring you up when they've had a few. That's practically friendship.",
        "Quiet from the {gang}, choom. Nice to send you a message that isn't bad news.",
        "The {gang} have lost interest. Mostly. A merc can work with mostly.",
        "Regina. The {gang} are nearly done with you. Don't give them a reason to start over.",
    ],
    "Down0": [
        "The {gang} have forgotten your face, V. Lucky you. Most don't get that far.",
        "Clean with the {gang}. I'd frame this message if I were you.",
        "Regina. Not a whisper about you from the {gang}. That's the best news I've had all week.",
        "The {gang} have let it go, choom. Go have a drink somewhere they don't drink.",
        "Done and dusted with the {gang}. Now, about that gig I had for you...",
    ],
}
for _k in MORE:
    HEAT["Regina"][_k] = HEAT["Regina"][_k] + MORE[_k]

# Regina standing in for a fixer V hasn't met yet: news about a gang that isn't hers. Mixed with her own pool.
STAND = {
    "Up1": [
        "Not my usual crowd, V, but word reached me: the {gang} have started asking about you.",
        "The {gang} aren't Watson business, but I hear things. They know your name now.",
        "A friend of a friend says the {gang} noticed you. Outside my turf, but I keep my ear to the ground.",
    ],
    "Up2": [
        "Outside my patch, V, but the {gang} are getting serious about you. Their fixer would tell you the same.",
        "I don't run with the {gang}, but I know people who do. They say you're on their list now.",
        "Got this second hand, choom: the {gang} sergeants are after you. Take it seriously anyway.",
    ],
    "Up3": [
        "The {gang} are a long way from Watson, V, and I can still hear them coming for you. That's bad.",
        "I've no pull with the {gang}, so I can't smooth this. Their lieutenants are hunting you. Be careful.",
        "News travels, V. The {gang} have put their lieutenants on you. I can't help on their turf.",
    ],
    "Up4": [
        "V, even out of my turf, the {gang} are loud enough to hear. Their bosses want you dead. Hide.",
        "I've no friends in the {gang} to call off. Their leadership wants you. Get somewhere safe now.",
        "Word from across town: the {gang} are going all in on you. I can't fix this one. Lie low.",
    ],
    "Down3": [
        "Heard from across town: the {gang} bosses have eased off you. Still dangerous out there.",
        "Not my crowd, but the {gang} have pulled back their top people. Small mercies, V.",
        "Second-hand, but good: the {gang} are no longer all in on you. Stay careful on their turf.",
    ],
    "Down2": [
        "My contacts say the {gang} are cooling on you, V. Their fixer would be pleased.",
        "Outside Watson, but the {gang} lieutenants have moved on. Good.",
        "Word reached me that the {gang} are calmer about you. Keep it that way.",
    ],
    "Down1": [
        "From what I hear, the {gang} barely remember you now. Nice work, choom.",
        "The {gang} aren't mine to watch, but I'm told they've lost interest. Good.",
        "Rumour says the {gang} have other problems now. You're not one of them.",
    ],
    "Down0": [
        "Not my turf, but I hear the {gang} have dropped it entirely. Clean slate, V.",
        "Word from across town: the {gang} are done with you. Enjoy it.",
        "The {gang} have let it go, I'm told. One less thing for me to worry about, choom.",
    ],
}
for _k in ["Up1", "Up2", "Up3", "Up4", "Down0", "Down1", "Down2", "Down3"]:
    D["HeatStandIn" + _k] = STAND[_k]

for _who in ["Regina", "Wakako", "Padre", "Dino", "Capitan", "Hands", "Dakota", "Rogue"]:
    for _k in ["Up1", "Up2", "Up3", "Up4", "Down0", "Down1", "Down2", "Down3"]:
        D["Heat" + _k + _who] = HEAT[_who][_k]

# ---- Living City LC1a: N54 news headlines (owner 22:44, 2026-12-06) ----
# Shown under an "N54 NEWS" header. {merc} is "a merc called V" or "an unidentified merc" (filled in News.reds).

# A senior member died (no killer known).
D["HeadDied"] = [
    "{title} {name} of the {gang} found dead in {district}. NCPD calls it gang business and closes the file.",
    "{district} wakes up to news that {name}, a {title} of the {gang}, is dead. Nobody saw anything.",
    "The {gang} lose {title} {name}. Body recovered in {district}; cause of death not released.",
    "{name}, known on the street as a {gang} {title}, is dead. Locals in {district} say the block went quiet overnight.",
    "Trauma Team confirms no contract for {name} of the {gang}. The {title} died in {district} before anyone called.",
    "Death notice from {district}: {title} {name}, {gang}. Expect a reshuffle at the top.",
    "{gang} {title} {name} is gone. Sources in {district} say the crew is already arguing over who's next.",
]
# A senior member was killed by a rival gang ({other} did it).
D["HeadFeudKill"] = [
    "Gang violence in {district}: {title} {name} of the {gang} killed in a clash with the {other}.",
    "The {other} claim the scalp of {gang} {title} {name}. {district} braces for payback.",
    "{name}, a {title} with the {gang}, gunned down in {district}. Witnesses point at the {other}.",
    "Bodies in {district} after the {other} catch {gang} {title} {name} off guard.",
    "NCPD reports a fatal shooting in {district}: {title} {name} of the {gang}. The {other} are suspected.",
    "The {gang} feud with the {other} turns deadly. {title} {name} won't be coming home.",
    "{district} residents told to stay inside after the {other} kill {gang} {title} {name}.",
]
# A senior member V left for dead never came back; the gang buried them.
D["HeadBuried"] = [
    "The {gang} bury {title} {name} in {district}. Word is {merc} put them down.",
    "Funeral in {district} for {gang} {title} {name}. The crew blames {merc}.",
    "{title} {name} of the {gang} is laid to rest. The street says {merc} was the last face they saw.",
    "{gang} mourners gather in {district} for {name}. Nobody is saying the name of {merc} out loud.",
    "The {gang} confirm {title} {name} is dead, and they are looking for {merc}.",
    "{district} quiet as the {gang} bury {name}, a {title}. Rumour pins it on {merc}.",
]
# Someone stepped up to rank 4 (second in command).
D["HeadSecond"] = [
    "Shake-up in the {gang}: {name} is now {title}, one step from the top.",
    "{name} rises to {title} of the {gang}. Rivals in {district} take note.",
    "The {gang} have a new {title}. {name} has been climbing for a while.",
    "Street sources say {name} is the {gang}'s new {title}. Expect more muscle in {district}.",
    "{name} moves up to {title} in the {gang}. The old guard isn't happy.",
    "New face near the top of the {gang}: {title} {name}, last seen in {district}.",
]
# Someone took the top seat (rank 5).
D["HeadHead"] = [
    "The {gang} have a new {title}. {name} now runs the show.",
    "{name} takes the top seat of the {gang}. {district} holds its breath.",
    "Power change in the {gang}: {name} is {title} now. Analysts expect a busy month for NCPD.",
    "It's official on the street: {name} leads the {gang} as {title}.",
    "{name} claims the {gang}. Their first order as {title}? Nobody's saying yet.",
    "The crown passes in the {gang}. {title} {name} has rivals to settle with.",
]
# NCPD arrested a senior member.
D["HeadArrest"] = [
    "NCPD arrests {gang} {title} {name} in {district}. Charges pending; bail expected by morning.",
    "{title} {name} of the {gang} in NCPD custody after a raid in {district}.",
    "Cuffs for {name}: the {gang} {title} was picked up in {district} last night.",
    "NCPD claims a win against the {gang}: {title} {name} taken off the street in {district}.",
    "{district} sees a rare arrest as NCPD hauls in {gang} {title} {name}.",
    "The {gang} lose {title} {name} to an NCPD cell. For now.",
]
# A member turned on their superior and took the seat.
D["HeadBetrayal"] = [
    "Knives out in the {gang}: {name} turned on the boss and took the {title} seat.",
    "Coup in the {gang}. {name} is {title} now, and the last one won't be complaining.",
    "Betrayal in {district}: {gang} member {name} climbs over a superior to become {title}.",
    "{name} settles an old score inside the {gang} and walks away as {title}.",
    "The {gang} eat their own: {name} takes the {title} seat by force.",
    "Loyalty runs short in the {gang}. {name} is the new {title}.",
]
# A senior member left one gang ({gang}) for another ({other}).
D["HeadDefection"] = [
    "{name}, once a {gang} {title}, has gone over to the {other}.",
    "Defection: {gang} {title} {name} now runs with the {other}. Expect bad blood in {district}.",
    "The {other} gain a {gang} veteran: {name} switched sides overnight.",
    "{name} walks out on the {gang} and into the arms of the {other}.",
    "The {gang} have a traitor problem. {title} {name} now wears {other} colours.",
    "Turncoat in {district}: {name} leaves the {gang} for the {other}.",
]
# Two factions went to war.
D["HeadWar"] = [
    "War on the streets: the {gang} and the {other} are done talking. NCPD urges caution citywide.",
    "Open conflict between the {gang} and the {other}. Expect roadblocks and worse.",
    "The {gang} and the {other} go to war. Insurance premiums for Night City rise again.",
    "Truce over: the {gang} and the {other} are shooting on sight.",
    "Gang war declared, sources say. The {gang} and the {other} want the same streets.",
    "Night City braces as the {gang} and the {other} start a war.",
]
# Two factions made peace.
D["HeadPeace"] = [
    "The {gang} and the {other} call a truce. Nobody expects it to last.",
    "Ceasefire between the {gang} and the {other}. NCPD takes the credit.",
    "Quiet returns as the {gang} and the {other} stop shooting, for now.",
    "The {gang} and the {other} shake hands. Street vendors call it good for business.",
    "Peace, of a kind: the {gang} and the {other} have put the guns down.",
    "The war between the {gang} and the {other} winds down. Bodies are still being counted.",
]
# One faction took another's hideout.
D["HeadHideout"] = [
    "The {gang} seize a {other} stronghold in {district}.",
    "Turf changes hands in {district}: the {gang} push the {other} out.",
    "{district} has new landlords. The {gang} took a {other} hideout overnight.",
    "Raid in {district}: the {other} lose ground to the {gang}.",
    "The {gang} plant their flag in {district} after driving off the {other}.",
    "Residents in {district} report new faces on the corner. The {gang} took over from the {other}.",
]

# ---- Living City LC1b: what a district's shopkeepers say about V (spoken before the news, see Nemesis/Talk.reds) ----
D["RepRespected"] = [
    "People round {district} speak well of you. I'll say the same.",
    "You've done right by {district}, V. Not everyone does.",
    "Word in {district} is you keep your promises. That counts for something here.",
    "Folks in {district} nod when your name comes up. Take the compliment.",
    "A merc who looks out for the block? Rare. {district} noticed.",
    "You're good for business, V. {district} knows it.",
    "Kids in {district} say you're all right. I'd trust their judgement over mine.",
    "Whatever you did in {district}, it worked. People are sleeping easier.",
]
D["RepFeared"] = [
    "Everyone in {district} lowers their voice when you walk by. Just so you know.",
    "I'll be quick, V. {district} has heard what you do to people.",
    "No trouble from me. {district} knows what happens to people who give you trouble.",
    "They say the {gang} cross the street when they see you coming. I believe it.",
    "Take what you need, V. I don't want to be the next story in {district}.",
    "You scare people in {district}. I'm trying not to be one of them.",
    "Some folks round here pray you'll move on. I'm not asking.",
    "Careful in {district}. Everybody's watching what you do, and nobody's smiling.",
]
D["RepHated"] = [
    "{district} remembers what you did, V. Don't expect smiles.",
    "I'll serve you. The rest of {district} would rather you didn't come back.",
    "You made enemies in {district}. Many of them are my customers.",
    "Folks in {district} spit when they say your name. Business is business.",
    "Hurt enough people on one block and the block remembers. {district} remembers.",
    "I don't want trouble. Pay, take your things, and go.",
    "People in {district} are still counting what you cost them.",
    "You're not welcome in half of {district}. I'm in the other half. Barely.",
]
D["RepNeutral"] = [
    "Nobody in {district} knows what to make of you yet. Fine by me.",
    "New face in {district}? Or an old one nobody noticed. What do you need?",
    "Quiet day in {district}. Quiet's good.",
    "You're not from round here, are you? {district} gets all kinds.",
    "{district} doesn't have an opinion on you yet. Don't give it one for free.",
    "Plenty come through {district}. Few stay in the memory. Your move.",
    "Slow morning in {district}. Browse as long as you like.",
    "Stranger or regular, same prices in {district}. Mostly.",
]
D["RepNews"] = [
    "Big thing in {district} lately: the {gang}. Everybody's got an opinion.",
    "If you want to know what {district} is talking about, it's the {gang}.",
    "You hear about the {gang}? {district} hasn't shut up about it.",
    "The {gang} are all anyone wants to talk about in {district} this week.",
    "Rough news about the {gang} came through {district} yesterday. People are on edge.",
    "Around {district}, the word is the {gang} aren't what they were.",
    "{district} has been buzzing about the {gang}. Make of it what you will.",
    "Everyone in {district} saw something about the {gang}. Nobody saw anything, of course.",
]

# ---- LC1c: the backup radio notice, under the gang's name (Nemesis/Backup.reds) ----
D["BackupCall"] = [
    "backup's coming.",
    "somebody just made a call. Backup's coming.",
    "they're radioing it in. Backup's on the way.",
    "one of them got on the radio. More are coming.",
    "reinforcements called. Don't stay long.",
    "a call went out. Cars are heading your way.",
    "the radio's crackling. Backup's coming.",
    "someone's calling it in. Expect company.",
]

# ---- LC3c: private contract texts. {nick} the one offering, {name} the target, {title} the target's title, {cost} the pay ----
D["ContractOffer"] = [
    "V. {nick} here. {title} {name} is in my way and in yours. {cost} eddies and you never heard from me. Say yes in CONTACTS.",
    "I need {name} gone. Nobody should see it. {cost} eddies, V, and a favour owed. It's in your CONTACTS.",
    "{nick}. You're the only one I trust with this. {title} {name}. {cost} eddies. Quietly.",
    "{title} {name} has outstayed the seat. {cost} eddies if they don't see you coming. - {nick}",
    "Private job, V. {name} of the {gang}. I pay {cost}. If it goes right, I owe you. - {nick}",
    "Between us: {name} has to go. {cost} eddies. Don't be seen. Don't be sloppy. - {nick}",
    "{nick}. {name} is bad for all of us. Take the job in CONTACTS: {cost} eddies, and I won't forget it.",
    "Come on, V. {title} {name} is a problem the {gang} won't fix. You will. {cost} eddies. - {nick}",
]
D["ContractThanks"] = [
    "It's done. I owe you, V. - {nick}",
    "Clean work. {nick} remembers. Call on me when you need it.",
    "{name} is gone and nobody's looking at me. I owe you one. - {nick}",
    "The seat's mine now. I won't forget what you did. - {nick}",
    "Good. I'll keep your name out of it. You have a friend in the {gang}. - {nick}",
]
D["ContractDeny"] = [
    "I don't know you, V. Whatever they say about {name}, it wasn't me. - {nick}",
    "You were seen. I had no part in this. Don't contact me again. - {nick}",
    "Sloppy. The {gang} know your face now. I never sent that message. - {nick}",
    "I never asked for that. Stay away from the {gang}. - {nick}",
    "Whoever hired you, it wasn't me. The {gang} know your face now. - {nick}",
]
D["DebtWarning"] = [
    "V. {nick}. The {gang} are sending someone your way. Keep your head down. I owe you this one.",
    "Heads up, V: a crew from the {gang} is looking for you. Consider us even for the favour. - {nick}",
    "The {gang} are coming for you, V. I can't stop it, but I can warn you. - {nick}",
    "Watch the street, V. The {gang} have your name. I wanted you to hear it from me. - {nick}",
    "Don't say where you heard it, V: the {gang} are coming for you. - {nick}",
]

D["CrewTygerClaws"] = [
    "I'm on my way, V. Honour first, then the knives.",
    "Hold on. I'm coming with the family's blessing.",
    "Ten seconds, V. Nobody touches you without answering to the Claws.",
    "Stay alive. I bring steel and manners.",
    "On my way. Let them learn what loyalty costs.",
]
D["CrewValentinos"] = [
    "Aguanta, V. Voy en camino, mano.",
    "I'm coming, hermano. Nobody hits family on our streets.",
    "Ten seconds. Bring the cross, I bring the lead.",
    "Don't die on me, V. The Valentinos are on their way.",
    "On my way, compa. Dios los perdone, yo no.",
]
D["CrewMaelstrom"] = [
    "Hang on, V. I'm coming in hot and chromed up.",
    "Ten seconds. Let's turn them into spare parts.",
    "On my way, choom. Bring a big magazine.",
    "Don't start the party without me. Maelstrom is rolling in.",
    "Coming, V. I've got new hardware to test on someone.",
]
D["CrewAnimals"] = [
    "I'm on my way, V. Gonna break something.",
    "Ten seconds. Keep 'em busy so I can hit 'em.",
    "Coming! Don't kill them all before I get there.",
    "Hold on, V. The pack is coming and it's hungry.",
    "On my way. Save one for me. A big one.",
]
D["CrewVoodooBoys"] = [
    "I'm coming, V. The net told me you need a friend.",
    "Ten seconds. Their cameras are already mine.",
    "On my way. Stay close to the shadows, I'll do the rest.",
    "Hold the line, V. Voodoo is routing through to you.",
    "Coming. Let me open the door to their nightmares.",
]
D["CrewSixthStreet"] = [
    "On my way, V. Fly the flag, hold your ground.",
    "Ten seconds, soldier. Sixth Street never leaves a man behind.",
    "I'm coming. Stay behind cover and keep the line.",
    "Hold tight, V. The veterans are on the move.",
    "Hang on. The block is yours. I'm bringing the rest of it.",
]
D["CrewScavengers"] = [
    "Hang on, V. I'm coming. I'll strip what's left after.",
    "Ten seconds. Keep them breathing till I get there. Spare parts.",
    "On my way, chum. Don't spill the good bits.",
    "Coming! Save their chrome for me.",
    "Hold on, V. The Scavs are on their way. Bring a bag.",
]
D["CrewTheMox"] = [
    "I'm on my way, V. Nobody hurts one of ours.",
    "Ten seconds. We look out for our own.",
    "Hold on, sister. The Mox are coming.",
    "On my way. They picked the wrong night.",
    "Coming, V. Stay up. I'll make them regret it.",
]
D["CrewWraiths"] = [
    "On my way, V. Keep the engine warm.",
    "Ten seconds. Dust and gunfire, my favourite.",
    "Hold on, choom. The Wraiths ride in.",
    "Coming. Nobody leaves the badlands alive without a fight.",
    "I'm rolling in, V. Stay low and keep the dust up.",
]
D["CrewBarghest"] = [
    "On my way, V. Contract is contract.",
    "Ten seconds. Securing your position.",
    "Moving to your location. Hold until contact.",
    "Squad inbound. Keep your head down, V.",
    "ETA ten seconds. Rules of engagement are off.",
]
D["CrewArasaka"] = [
    "Understood. I will be there shortly, V.",
    "Ten seconds. Your enemies are an inconvenience to the corporation.",
    "Moving to assist. Please remain alive.",
    "Dispatched. We handle this discreetly.",
    "On my way. This will be tidy.",
]
D["CrewMilitech"] = [
    "Copy that, V. On my way. Fire team inbound.",
    "Ten seconds. Hold the position.",
    "Moving in. Watch your sectors.",
    "Inbound with support, V. Stay frosty.",
    "ETA ten. Weapons free.",
]
D["CrewNCPD"] = [
    "Dispatch copies, V. Unit en route.",
    "Ten seconds. Off the record, but I'm coming.",
    "On my way. Keep it contained.",
    "Hold on, V. I'll cover you. Don't ask me how this looks on paper.",
    "Coming. Don't make me explain this to the Captain.",
]

# Boss fight news (owner 2026-12-10, Core/BossNews.reds): N54 headlines about a gang head's fight with V, by gang.
# BossSurvived / BossKilled: about 30 game minutes after the fight. BossHeir: when the heir takes a dead head's seat.
# {boss} the boss title (Oyabun, Prophet of Chrome...), {district} where it happened, {merc} V or an unidentified merc.
# Headline events save pool and line numbers: add new pools and lines at the END only, never reorder or remove.
D["BossSurvivedTygerClaws"] = [
    "Steel and gunfire in {district}. Tyger Claws {boss} {name} walks away from the bloodbath on two feet. NCPD response time: forty minutes.",
    "Katanas out in {district}: a street war with {merc} leaves bodies on the pavement, but Tyger Claws {boss} {name} is confirmed alive.",
    "Neon-lit carnage in {district}. Witnesses say Tyger Claws {boss} {name} vanished into the crowd, bloodied but breathing.",
    "{district} shopkeepers pull the shutters as Tyger Claws {boss} {name} survives an ambush. The Claws say the debt will be collected.",
    "Survivor of the night: Tyger Claws {boss} {name} limps out of a firefight in {district}. Clan doctors reportedly on overtime.",
]
D["BossSurvivedMaelstrom"] = [
    "Chrome and carnage in {district}. Maelstrom's {boss}, {name}, survives a running street war. Witnesses: more metal than man, and still standing.",
    "Sparks, screams and gunfire in {district}. Maelstrom {boss} {name} drags a shredded chassis home, alive.",
    "Static on every channel: Maelstrom {boss} {name} walks out of a firefight with {merc} in {district}, still ticking.",
    "Maelstrom {boss} {name} confirmed alive after a bloodbath in {district}. Ripperdocs across the city report a run on spare parts.",
    "Not dead, just rebooting: Maelstrom {boss} {name} survives a brutal clash in {district}. Locals brace for the backlash.",
]
D["BossSurvivedValentinos"] = [
    "Shots fired in {district}. Valentinos {boss} {name} bleeds, but lives. Locals light candles anyway.",
    "Gold chains and bullet casings in {district}. Valentinos {boss} {name} survives a street war with {merc}.",
    "Santa Muerte smiles on {name}: the Valentinos {boss} walks out of a firefight in {district} alive.",
    "Lowriders circle {district} after Valentinos {boss} {name} survives an attack. The familia says nobody rests until it is answered.",
    "Confirmed alive: Valentinos {boss} {name}, after a night of gunfire in {district}. Church bells and gunshots, in that order.",
]
D["BossSurvivedSixthStreet"] = [
    "Firefight in {district}. 6th Street {boss} {name} survives and calls it a patriot's duty. Neighbours call it Tuesday.",
    "6th Street {boss} {name} confirmed alive after a street battle with {merc} in {district}. The vets are reloading.",
    "Flags at full mast: 6th Street {boss} {name} walks out of an ambush in {district}, wounded but standing.",
    "Militia rumble in {district}. 6th Street's {boss}, {name}, survives the night and promises retaliation.",
    "Gunfire rattles {district}. 6th Street {boss} {name} made it out alive. Recruiting posters go up by morning.",
]
D["BossSurvivedAnimals"] = [
    "Bone-cracking brawl in {district}. Animals {boss} {name} walks away bruised and still hungry.",
    "Animals {boss} {name} survives a street fight with {merc} in {district}. Gym owners report record attendance.",
    "Blood, sweat and gunfire in {district}. Animals {boss} {name} confirmed alive, and reportedly laughing about it.",
    "Medics in {district} treat a dozen injured after a brawl. Animals {boss} {name} refused treatment and walked home.",
    "Still the {boss}: {name} of the Animals survives a savage clash in {district}. The pack howls tonight.",
]
D["BossSurvivedVoodooBoys"] = [
    "The Net hums in {district}. Voodoo Boys {boss} {name} survives a street clash with {merc}. Witnesses report optics glitching for hours.",
    "Voodoo Boys {boss} {name} confirmed alive after violence in {district}. NetWatch is said to be monitoring the situation.",
    "The loa protect their own. Voodoo Boys {boss} {name} walks out of a firefight in {district}, unharmed by most accounts.",
    "Blackouts across {district} after a Voodoo Boys shootout. {boss} {name} survived and vanished into the subnet.",
    "Smoke, static and gunfire in {district}. Voodoo Boys {boss} {name} lives to jack in another day.",
]
D["BossSurvivedScavengers"] = [
    "Butchery in {district}. Scavengers {boss} {name} survives a bloody clash, and the chop shops stay open.",
    "Scavengers {boss} {name} confirmed alive after a fight with {merc} in {district}. Residents told to lock their doors and check their kidneys.",
    "Gunfire and chainsaws in {district}. The Scavs' {boss}, {name}, slipped away alive.",
    "{district} recoils from a Scav bloodbath. {boss} {name} walked out of it, carrying spares.",
    "Still breathing, still cutting: Scavengers {boss} {name} survives a street war in {district}.",
]
D["BossSurvivedTheMox"] = [
    "Trouble in {district}. Mox {boss} {name} survives a violent clash, and the Mox say they protect their own.",
    "Mox {boss} {name} confirmed alive after a fight with {merc} in {district}. Lizzie's is serving free drinks to the crew.",
    "Neon, knives and gunfire in {district}. Mox {boss} {name} walked out alive, and angry.",
    "The Mox's {boss}, {name}, survives an attack in {district}. Bouncers across the city double their shifts.",
    "Bruised but unbroken: Mox {boss} {name} came through a street war in {district}.",
]
D["BossSurvivedWraiths"] = [
    "Dust and gunfire in {district}. Wraiths {boss} {name} rides away alive. Nomad clans call it bad news.",
    "Wraiths {boss} {name} confirmed alive after a clash with {merc} in {district}. Badlands raids expected to rise.",
    "The ghost won't die: Wraiths {boss} {name} survives a street war in {district}.",
    "Engines roar out of {district}. Wraiths {boss} {name} escaped a firefight, bloodied and still in charge.",
    "Wraiths {boss} {name} lives. Witnesses in {district} saw the convoy leave before NCPD arrived.",
]
D["BossSurvivedBarghest"] = [
    "Military-grade firefight in {district}. Barghest {boss} {name} survives, and the Dogtown checkpoints tighten.",
    "Barghest {boss} {name} confirmed alive after a clash with {merc} in {district}. The militia calls it a training exercise.",
    "Drones and gunfire over {district}. Barghest {boss} {name} walks out of it, wounded and furious.",
    "Barghest {boss} {name} survives an attack in {district}. Dogtown black market prices jump overnight.",
    "Still in command: Barghest {boss} {name} comes through a street war in {district} alive.",
]
D["BossSurvivedArasaka"] = [
    "Corporate violence in {district}. Arasaka confirms its {boss}, {name}, survived an incident. No further comment.",
    "Arasaka {boss} {name} walked away from a firefight with {merc} in {district}. Corporate cleaners on site within minutes.",
    "Silent blades and loud guns in {district}. Arasaka {boss} {name} confirmed alive, location undisclosed.",
    "Arasaka stock steady after its {boss}, {name}, survives an attack in {district}. Investors told all assets are secure.",
    "Shadows in {district}: Arasaka {boss} {name} survives a street war. Witnesses report memory gaps.",
]
D["BossSurvivedMilitech"] = [
    "Militech {boss} {name} survives a firefight in {district}. A spokesperson calls it a live product demonstration.",
    "Heavy ordnance in {district}. Militech {boss} {name} confirmed alive after a clash with {merc}.",
    "Militech's {boss}, {name}, walks out of an ambush in {district}. Defence contracts unaffected.",
    "Smoke over {district}. Militech {boss} {name} survives, and the company promises a measured escalation.",
    "Still in the field: Militech {boss} {name} came through a street war in {district} alive.",
]
D["BossSurvivedNCPD"] = [
    "Officer involved in {district}. NCPD {boss} {name} survives a street battle with {merc}. The department calls it an ongoing investigation.",
    "NCPD {boss} {name} confirmed alive after a shootout in {district}. Internal Affairs already asking questions.",
    "Sirens all night in {district}. NCPD {boss} {name} walked out of it, and the precinct is out for blood.",
    "Shots fired at police in {district}. NCPD {boss} {name} survived, and a citywide manhunt is rumoured.",
    "Badge still shining: NCPD {boss} {name} came through a firefight in {district} alive.",
]
D["BossKilledTygerClaws"] = [
    "The Tyger Claws lose their {boss}. {name} cut down in {district} in a fight with {merc}. Clan lanterns burn low tonight.",
    "Blood on the neon: Tyger Claws {boss} {name} confirmed dead after a street war in {district}. The clan has gone silent.",
    "{district} wakes to a body under the lanterns. Tyger Claws {boss} {name} is dead, and the protection money stops, for now.",
    "Flatlined: Tyger Claws {boss} {name} fell in {district}. Sources speak of honour lost and a clan looking for blood.",
    "End of a dynasty? Tyger Claws {boss} {name} killed in {district}. NCPD calls it an internal matter.",
]
D["BossKilledMaelstrom"] = [
    "The Static goes quiet. Maelstrom {boss} {name} is dead after a street war in {district}. Scrap dealers are already circling.",
    "Maelstrom {boss} {name} flatlined in {district}. Witnesses say it took {merc} longer to kill the chrome than the flesh.",
    "Wires cut: Maelstrom's {boss}, {name}, confirmed dead in {district}. NCPD estimates two tonnes of cyberware left at the scene.",
    "{district} counts the cost of a chrome-fuelled shootout. Maelstrom {boss} {name} did not walk away.",
    "Maelstrom loses its {boss}. {name} died in {district}, and the All Foods crowd is fighting over the parts.",
]
D["BossKilledValentinos"] = [
    "Valentinos {boss} {name} is dead after a gunfight in {district}. The familia gathers at the shrine tonight.",
    "La Familia in mourning: {name}, {boss} of the Valentinos, killed in {district} by {merc}.",
    "Candles burn across {district} for Valentinos {boss} {name}, confirmed dead after a street war. Retribution is expected.",
    "The crown falls. Valentinos {boss} {name} gunned down in {district}, and NCPD keeps its distance.",
    "No more gold for {name}. The Valentinos {boss} died in {district}, and the familia wants a name.",
]
D["BossKilledSixthStreet"] = [
    "6th Street {boss} {name} is dead after a firefight in {district}. The Patriots promise justice. The neighbours promise to stay indoors.",
    "Taps for {name}: 6th Street's {boss} killed in {district}. The gang vows no one left behind, a little late.",
    "Flags at half mast across {district}. 6th Street {boss} {name} confirmed dead after a battle with {merc}.",
    "Fallen in {district}: 6th Street {boss} {name}. NCPD reports heavy weapons and no witnesses willing to talk.",
    "The 6th loses its {boss}. {name} died in a street war in {district}, and the vets are already arguing over the chain of command.",
]
D["BossKilledAnimals"] = [
    "{boss} down. Animals boss {name} was killed in a street brawl in {district} by {merc}. Trauma Team arrived to find nothing left to save.",
    "The pack loses its {boss}. Animals heavyweight {name} confirmed dead after a fight in {district}.",
    "Muscle wasn't enough: Animals {boss} {name} died in {district}. The gyms are closed out of respect, or fear.",
    "{district} sees the end of {name}. The Animals {boss} went down swinging, and stayed down.",
    "Animals {boss} {name} is dead. Witnesses in {district} say the fight sounded like a car crash.",
]
D["BossKilledVoodooBoys"] = [
    "Pacifica goes dark. Voodoo Boys {boss} {name} flatlined in {district}. NetWatch declines to comment on reports of a fried subnet.",
    "The loa go quiet: Voodoo Boys {boss} {name} confirmed dead after a fight in {district}.",
    "Voodoo Boys {boss} {name} is dead. Netrunners across {district} report a scream on every channel at the moment of death.",
    "Disconnected for good: {name}, {boss} of the Voodoo Boys, killed by {merc} in {district}.",
    "A shrine goes cold in {district}. Voodoo Boys {boss} {name} died in a street war, and the Net is buzzing with rumours.",
]
D["BossKilledScavengers"] = [
    "Scavengers {boss} {name} is dead after a street fight in {district}. Nobody is mourning, and the organ market is spooked.",
    "The {boss} butchered: Scav chief {name} killed in {district} by {merc}. Locals call it overdue.",
    "{district} breathes easier. Scavengers {boss} {name} confirmed dead, and the chop shop is reportedly empty.",
    "Scav {boss} {name} flatlined in {district}. Investigators say the scene looked like the Scavs' own work, in reverse.",
    "End of the line for {name}. The Scavengers' {boss} died in {district}, and the gang is fighting over the scraps.",
]
D["BossKilledTheMox"] = [
    "The Mox mourn their {boss}. {name} killed in {district}, and Lizzie's closes its doors for the night.",
    "Mox {boss} {name} confirmed dead after violence in {district}. The crew promises the streets will remember.",
    "Pink neon dims in {district}. Mox {boss} {name} died in a street fight with {merc}.",
    "Murder in {district}: Mox {boss} {name} is dead. The workers the Mox protect are asking who's next.",
    "The Mox lose their {boss}. {name} fell in {district}, and the crew is out for answers.",
]
D["BossKilledWraiths"] = [
    "Wraiths {boss} {name} is dead after a fight in {district}. The raiders burn a car in tribute.",
    "No more ghost stories: Wraiths {boss} {name} killed in {district} by {merc}.",
    "{district} counts the wreckage. Wraiths {boss} {name} confirmed dead, and the convoy scattered into the Badlands.",
    "The {boss} falls. Wraiths chief {name} died in a street war in {district}, and the nomad clans breathe out.",
    "Wraiths lose their {boss}. {name} died in {district}, and the raiders are already circling for the top spot.",
]
D["BossKilledBarghest"] = [
    "Barghest {boss} {name} is dead after a firefight in {district}. The Dogtown chain of command is in chaos.",
    "Barghest loses its {boss}. {name} killed in {district} by {merc}, and the militia promises a reckoning.",
    "Flags down in Dogtown. Barghest {boss} {name} confirmed dead after violence in {district}.",
    "KIA: Barghest {boss} {name}, in {district}. Smugglers are already testing the checkpoints.",
    "The {boss} falls. Barghest commander {name} died in {district}, and the militia is counting its guns.",
]
D["BossKilledArasaka"] = [
    "Arasaka {boss} {name} is dead after violence in {district}. The corporation denies the {boss} ever existed.",
    "Arasaka loses a {boss}: {name} killed by {merc} in {district}. Shares dip 0.3 percent.",
    "Corporate obituary: Arasaka {boss} {name} died in {district}. The tower calls it a regrettable loss of an asset.",
    "Crime scene in {district} sealed by Arasaka security. Sources confirm the {boss}, {name}, is dead.",
    "The {boss} falls. Arasaka's {name} killed in {district}, and the company promises a proportionate response.",
]
D["BossKilledMilitech"] = [
    "Militech {boss} {name} is dead after a firefight in {district}. The company is reviewing its options.",
    "Militech loses its {boss}. {name} killed in {district} by {merc}, and Militech stock slides.",
    "{district} under lockdown as Militech confirms the death of its {boss}, {name}.",
    "Operation failed: Militech {boss} {name} KIA in {district}. Corporate PR calls it a strategic setback.",
    "The {boss} falls. Militech's {name} died in {district}, and the corp wants a name.",
]
D["BossKilledNCPD"] = [
    "NCPD {boss} {name} is dead after a shootout in {district}. The precinct flies its flag at half mast.",
    "Cop killed in {district}: NCPD {boss} {name} died in a fight with {merc}. MaxTac on standby.",
    "{district} under lockdown after NCPD confirms the death of {boss} {name}.",
    "End of watch: NCPD {boss} {name}, killed in {district}. The department promises justice, and residents doubt it.",
    "The NCPD loses a {boss}. {name} died in a street war in {district}, and every patrol is on edge.",
]
D["BossHeirTygerClaws"] = [
    "The Tyger Claws are back on the prowl. Street talk in {district} names {name} as the new {boss}. Shopkeepers are already paying again.",
    "A new blade at the top: rumours out of {district} say {name} now leads the Tyger Claws as {boss}. Expect the clan to sharpen up.",
    "The Claws regroup. Insiders in {district} whisper that {name} has taken the {boss}'s seat, and the racket is back in business.",
    "Tyger Claws rising again in {district}. The new {boss}, said to be {name}, is reportedly settling old scores already.",
    "From the ashes of the old {boss}, {name}. Tyger Claws colours are back on every corner in {district}.",
]
D["BossHeirMaelstrom"] = [
    "Maelstrom rises from the scrap heap. Rumours out of {district} crown {name} the new {boss}, and the gang is buying ammo in bulk.",
    "New voice in the Static: {name} has reportedly taken over Maelstrom as {boss}. {district} hears the engines rev again.",
    "Maelstrom is back online. Sources in {district} say {name} now runs the gang, with fresh chrome and a short temper.",
    "Rebooted and reloaded: whispers in {district} name {name} as Maelstrom's new {boss}. Expect red optics on every corner.",
    "The chrome cult has a new prophet. {name} is said to lead Maelstrom as {boss}, and {district} is already paying for it.",
]
D["BossHeirValentinos"] = [
    "The Valentinos ride again. Word in {district} is that {name} has taken the crown as {boss}.",
    "A new {boss} for La Familia: rumours say {name} now leads the Valentinos, and {district} is painted gold again.",
    "Lowriders back on the boulevard. Street talk in {district} names {name} as the Valentinos' new {boss}.",
    "The familia rises. {name} is said to be the new Valentinos {boss}, blessed at the shrine in {district}.",
    "Valentinos regroup under {name}. Sources in {district} say the new {boss} has already called in old debts.",
]
D["BossHeirSixthStreet"] = [
    "6th Street is back in formation. Rumours in {district} name {name} as the new {boss}.",
    "New orders for the Patriots: {name} has reportedly taken command of 6th Street as {boss}. {district} braces.",
    "The 6th regroups. Sources in {district} say {name} now holds the {boss}'s rank, and the patrols are back.",
    "From the ranks to the top: {name} is said to lead 6th Street as {boss}. Recruitment in {district} is booming.",
    "6th Street on the rise again under {name}. The new {boss} has the vets marching through {district} once more.",
]
D["BossHeirAnimals"] = [
    "The pack has a new {boss}. Rumours in {district} say {name} won the title the Animals way: with fists.",
    "Animals back on the rise. Street talk names {name} as the new {boss}, and {district} hears the howling again.",
    "New muscle at the top: {name} is said to lead the Animals now. Gyms in {district} are full by dawn.",
    "The Animals regroup under {name}. The new {boss} has reportedly broken three challengers in {district} already.",
    "Survival of the strongest: sources in {district} crown {name} the Animals' new {boss}.",
]
D["BossHeirVoodooBoys"] = [
    "The Voodoo Boys are back online. Whispers on the Net name {name} as the new {boss}, and {district} feels it.",
    "New voice of the loa: {name} has reportedly taken the Voodoo Boys' highest seat as {boss}. Signals spike over {district}.",
    "The Voodoo Boys rise again. Sources in {district} say {name} now speaks for the loa as {boss}.",
    "Subnets light up across {district}. Rumour has it {name} is the Voodoo Boys' new {boss}.",
    "From the old {boss}'s code, a new one: {name} leads the Voodoo Boys now, say netrunners in {district}.",
]
D["BossHeirScavengers"] = [
    "The {boss} is dead, long live the {boss}. Sources say {name} now runs what's left of the Scavs, and the chop shops in {district} are open again.",
    "Scavengers back in business. Street talk in {district} names {name} as the new {boss}.",
    "Missing persons reports rise in {district}. Rumours say {name} has taken over the Scavengers as {boss}.",
    "A new {boss} sharpens the knives: {name} reportedly leads the Scavs now. {district} hides its valuables.",
    "The Scavs regroup under {name}. The new {boss} has the vans rolling through {district} again.",
]
D["BossHeirTheMox"] = [
    "The Mox are standing tall again. Word in {district} is that {name} is the new {boss}.",
    "New guardian on the block: {name} reportedly leads the Mox now, and {district} feels a little safer. Or not.",
    "Mox regroup under {name}. The new {boss} has bouncers back on every door in {district}.",
    "Rumours from Lizzie's: {name} is the Mox's new {boss}. Expect the crew out in force in {district}.",
    "The Mox rise again. Sources in {district} say {name} took the {boss}'s seat with the crew's blessing.",
]
D["BossHeirWraiths"] = [
    "The Wraiths ride again. Rumours in {district} name {name} as the new {boss}.",
    "A new {boss} haunts the Badlands: {name} reportedly leads the Wraiths now. {district} hears engines at night.",
    "Wraiths on the rise under {name}. Sources say the new {boss} is planning raids beyond {district}.",
    "The ghosts regroup. Street talk in {district} says {name} won the Wraiths' top seat in a fight to the death.",
    "Raider convoys back on the road. {name}, the Wraiths' new {boss}, is said to be calling the shots from {district}.",
]
D["BossHeirBarghest"] = [
    "Barghest back in formation. Rumours in {district} name {name} as the new {boss}.",
    "New orders in Dogtown: {name} reportedly commands Barghest as {boss}. Checkpoints in {district} are back up.",
    "Barghest rises again under {name}. The new {boss} is said to be tightening the grip on {district}.",
    "Sources in {district} say {name} took command of Barghest as {boss}. The black market holds its breath.",
    "The militia regroups. {name}, the new Barghest {boss}, is reportedly purging the ranks in {district}.",
]
D["BossHeirArasaka"] = [
    "Arasaka fills the gap. Insiders say {name} is the new {boss}, and operations in {district} resume.",
    "Business as usual: rumours name {name} as Arasaka's new {boss}. Security in {district} doubles overnight.",
    "Arasaka restructures. Sources say {name} now holds the {boss}'s office, and {district} is under watch.",
    "A new {boss} in the tower: {name} reportedly takes over Arasaka's street operations in {district}.",
    "Arasaka back on the rise. Corporate whispers in {district} name {name} as the new {boss}.",
]
D["BossHeirMilitech"] = [
    "Militech back in the game. Sources in {district} name {name} as the new {boss}.",
    "New command at Militech: {name} reportedly takes over as {boss}. Patrols in {district} resume at dawn.",
    "Militech regroups under {name}. The new {boss} is said to be reinforcing {district}.",
    "Rumours from {district}: {name} is Militech's new {boss}, and the convoys are rolling again.",
    "Militech rises again. Insiders say {name} took the {boss}'s post with a mandate to restore order in {district}.",
]
D["BossHeirNCPD"] = [
    "NCPD names a new {boss}. Rumours say {name} has taken over the precinct, and patrols in {district} are doubling.",
    "Back on the beat: {name} is reportedly the NCPD's new {boss}. {district} sees more sirens already.",
    "The NCPD regroups. Sources in {district} name {name} as the new {boss}, with a reputation for zero tolerance.",
    "New boss at the precinct: {name} takes over as {boss}, and {district} gets a crackdown.",
    "NCPD on the rise in {district}. {name}, the new {boss}, promises to take the streets back.",
]

# The new head's first text to V after a boss died in a boss fight (owner 2026-12-10). {name} the dead boss,
# {boss} the new head's boss title. Texts save pool and line numbers: add at the END only.
D["BossHeirTextTygerClaws"] = [
    "{name} lost face to you, V. I am the {boss} now, and the clan does not forget a debt.",
    "You cut down {name}. You opened a seat for me. I will repay you, with steel.",
    "The lanterns burned for {name} last night. Tonight they burn for you, V.",
    "I took {name}'s seat, merc. I also took the debt you owe it. Expect a visit.",
    "{name} underestimated you. I won't. The new {boss} sends regards.",
]
D["BossHeirTextMaelstrom"] = [
    "You scrapped {name}, V. The Static picked me. I'm the {boss} now, and I'm wired to hate you.",
    "{name}'s chrome is mine now. So is the grudge. Sleep light, meat.",
    "New voice in the Static, V. It keeps saying your name. {name} would be proud.",
    "I stripped {name}'s parts and took the seat. Next parts I strip are yours.",
    "{name} is dead. Long live the {boss}. That's me, V. Run.",
]
D["BossHeirTextValentinos"] = [
    "You put {name} in the ground, V. The familia gave me the crown. Now I give you the bill.",
    "I lit a candle for {name}. The next one is for you, merc.",
    "{name} was family. I'm the {boss} now, and family settles debts.",
    "La Santa saw what you did to {name}, V. So did I.",
    "{name}'s crown is heavy, V. You made it heavy. I'll make you carry it.",
]
D["BossHeirTextSixthStreet"] = [
    "You took out {name}, V. Chain of command says I'm the {boss} now. Orders: find you.",
    "{name} died on your watch. I'm on mine now. Rules of engagement are off.",
    "You killed {name}. New {boss}, same war. You're the war, V.",
    "I stood over {name}'s flag. Then I picked it up. You're next on the list.",
    "6th Street doesn't leave {name} behind, merc. We come back for the ones who made our dead.",
]
D["BossHeirTextAnimals"] = [
    "You beat {name}, V. I beat everyone else to take the seat. You're next.",
    "The pack chose me after {name} fell. Pack wants blood. Yours.",
    "{name} was soft. I'm the {boss} now. I'm not.",
    "{name}'s seat is mine now, V. I trained twelve hours for it. Twelve more and I'm ready for you.",
    "Heard you dropped {name}. Cute. Come try the new {boss}.",
]
D["BossHeirTextVoodooBoys"] = [
    "The loa spoke after {name} fell, V. They spoke my name. Then they spoke yours.",
    "I am the {boss} now. {name}'s ghost still whispers about you.",
    "You cut {name}'s line, merc. I've traced yours. All the way to you.",
    "Pacifica mourns {name}. I don't mourn. I hunt.",
    "The Net remembers what you did to {name}, V. So does the new {boss}.",
]
D["BossHeirTextScavengers"] = [
    "You did {name} a favour, V. I'm the {boss} now. I'll do you one: I'll make it quick. Maybe.",
    "{name}'s knives are mine now. They still have your name on them.",
    "{name}'s gone. New {boss}, V. Same price on your organs. Higher, actually.",
    "I picked {name}'s body clean and took the seat. You're next on the table.",
    "The Scavs ate what was left of {name}, merc. Then they eat whoever made the mess.",
]
D["BossHeirTextTheMox"] = [
    "You took {name} from us, V. I'm the {boss} now, and I protect my own. Starting with revenge.",
    "Lizzie's closed for {name}. It opens again when you're done.",
    "{name} kept this crew safe. I keep it angry. Watch yourself.",
    "I'm the new {boss}, V. The Mox remember every face. {name}'s is on the wall, and so is yours.",
    "You hurt the family when you killed {name}. The family hits back.",
]
D["BossHeirTextWraiths"] = [
    "You ran {name} off the road for good, V. I'm the {boss} now, and I ride for you.",
    "{name}'s bike is mine now. It still has room for your corpse.",
    "The Badlands heard what you did to {name}. They heard my engines next.",
    "{name} is dust, merc. New {boss}. Same dust. More guns.",
    "I burned a car for {name}. Next fire is yours.",
]
D["BossHeirTextBarghest"] = [
    "You eliminated {name}, V. Command passes to me. First order: neutralise the merc.",
    "{name} was a soldier. I'm the {boss} now. Soldiers finish missions.",
    "Dogtown salutes {name}. Then it reloads. You're the target.",
    "New {boss} in command, V. {name}'s file is closed. Yours is on my desk.",
    "I inherited {name}'s rank and {name}'s war. You.",
]
D["BossHeirTextArasaka"] = [
    "The corporation has appointed me {boss} following the loss of {name}. You are now a priority, V.",
    "{name} was an asset. You were a liability. I correct liabilities.",
    "I took {name}'s office, V. I also took the file on you. It is thorough.",
    "Arasaka does not forget {name}, merc. Neither does its new {boss}.",
    "Your actions against {name} have been reviewed. The response has been approved.",
]
D["BossHeirTextMilitech"] = [
    "Following the loss of {name}, I am the {boss}. You are now my operational focus, V.",
    "{name} underestimated you. My threat assessment won't.",
    "{name} signed your contract, V. New {boss}, same contract. Your name is at the top of it.",
    "I read {name}'s after-action report, merc. The next one will be about you.",
    "Militech replaced {name} in an hour. You will not be replaced. You'll just be gone.",
]
D["BossHeirTextNCPD"] = [
    "You killed {name}, V. I'm the {boss} now. Consider this your only warning.",
    "{name} wore the badge with honour. I wear it with a grudge.",
    "{name}'s badge is on the wall, merc. There's a new {boss} at the precinct, and every patrol has your face.",
    "I signed {name}'s death report. Next one I sign is yours.",
    "End of watch for {name}. Start of the hunt for you.",
]
