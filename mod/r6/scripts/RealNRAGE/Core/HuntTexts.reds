module RealNRAGE.Core

// The fair warning a rank 3+ hunter texts V before the squad comes (Living City LC1c). James 2026-12-08: 20 lines per
// gang in the gang's own voice, picked at random, never one of the last few that gang sent. Written fresh for this
// mod, name-free (the text is already signed by the hunter). A text saves only the gang and the line's index, so
// lines may be reworded but new ones go at the END of a pool (old saves keep pointing at the same index).
// Script rather than data layer: every other text of the mod is a script line, and a pool in TweakDB would add a
// lookup and a second place to edit for no change in game.
public abstract class RNHuntTexts {
  // Lines each gang's pool must hold (self-test) and how many of a gang's last warnings a new pick avoids.
  public static func PoolSize() -> Int32 { return 20; }
  public static func Recent() -> Int32 { return 3; }

  // Used for a gang without a pool of its own (a gang added later): the three original lines and a few more.
  public static func Generic() -> array<String> {
    return [
      "Every scar's got your name on it. See you soon.",
      "You should've made sure. Next time I make sure.",
      "Still breathing, V. Not for long.",
      "Keep looking over your shoulder. I'm already there.",
      "Thought you'd seen the last of me? I'm close.",
      "Finish your drink, V. It's your last quiet one."
    ];
  }

  public static func Lines(gang: CName) -> array<String> {
    switch gang {
      case n"TygerClaws": return [
        "You dishonoured the Claws. Tonight I take it back.",
        "Sharpen nothing, pray to no one. My blade is already drawn.",
        "Japantown remembers every insult, V. So do I.",
        "Sayonara is a word for friends. You get none.",
        "Hear that engine? That's me, and I'm not slowing down.",
        "The clan gave the order. I asked to carry it out.",
        "You cut me once. I'll return the favour, with interest.",
        "A Claw never forgets a face. Yours is on my wall.",
        "Light some incense for yourself. I'm on my way.",
        "Neon's pretty tonight. Shame you won't see much more of it.",
        "Bow or run. Either way I'm coming.",
        "My katana's been quiet too long. It wants you.",
        "You walked our streets like you owned them. Lesson's coming.",
        "The Claws settle debts in steel. Yours is due.",
        "Count the lanterns on your way home. I'll be behind one.",
        "Every scar's got your name on it. See you soon.",
        "I bled for my rank. You'll bleed for taking a piece of it.",
        "Face me with some honour, V. It's more than you showed us.",
        "Old men in the clan say patience wins. I'm done being patient.",
        "Keep your back to the wall. It won't help."
      ];
      case n"Maelstrom": return [
        "Your signal's lit up on every scanner we own. Here we come.",
        "Static in my head keeps saying your name. Time to make it stop.",
        "We're gonna strip your chrome and wear it, V.",
        "Every scar's got your name on it. See you soon.",
        "You should've made sure. Next time I make sure.",
        "Fresh optics, fresh grudge. Guess which one's for you.",
        "Run, choom. Makes the hunt more fun.",
        "The meat in you is weak. The chrome in me is hungry.",
        "Loading the boys up now. Bring your best, it won't be enough.",
        "Heard you like clean cuts. We don't.",
        "My new arm's itching. I know exactly what'll scratch it.",
        "You broke some of our toys. We're coming to break you.",
        "Can you hear the feedback, V? That's the sound of us getting close.",
        "Glitch in your future. Name's on my list.",
        "Our boss wants your head. I want everything else.",
        "Nothing human left in me to beg to. Remember that.",
        "Boosted, wired, pissed off. See you in a few.",
        "We're the noise in the walls, V. And the walls are closing in.",
        "Your heartbeat's on my HUD. It's about to spike.",
        "Upgrade's done. Testing it on you."
      ];
      case n"Valentinos": return [
        "You disrespected la familia. Now la familia comes for you.",
        "Light a candle to your saints, V. You'll need them.",
        "Heywood doesn't forget, hermano. Neither do I.",
        "My abuela taught me to forgive. She never met you.",
        "Every scar's got your name on it. See you soon.",
        "Gold on my chest, your blood on my hands. That's the plan.",
        "Polish your shoes, V. You're going to a funeral.",
        "La Virgen watches over us. Nobody's watching over you.",
        "You came into our barrio like you owned it. Big mistake.",
        "Honour's a debt. You owe a lot of it.",
        "The cars are warm and the boys are ready. Vámonos.",
        "Should've stayed out of Valentino streets, ese.",
        "You put my hermanos in the ground. Your turn.",
        "Say goodbye to whoever you love. Make it a good one.",
        "Familia first, revenge second, you last.",
        "You should've made sure. Next time I make sure.",
        "I said a rosary for you. Didn't mean it.",
        "Our murals have room for one more name. Yours, crossed out.",
        "Respect is earned, V. You'll pay for yours in blood.",
        "Tonight the barrio settles accounts."
      ];
      case n"SixthStreet": return [
        "Target acquired. Squad's moving. Hope you made peace.",
        "You hit our perimeter, V. Now we hit back.",
        "Sixth Street protects its own. You're not one of them.",
        "We drilled for scum like you. Time to run the play.",
        "Every scar's got your name on it. See you soon.",
        "This is your one warning. Patriots don't need two.",
        "Boots on the ground, rounds in the chamber. ETA soon.",
        "Santo Domingo is ours. You're trespassing.",
        "I served for this city. I'll serve you up too.",
        "Rules of engagement: none. Not for you.",
        "Flag's up, safety's off. We're coming.",
        "You should've made sure. Next time I make sure.",
        "You shot at Sixth Street. Sixth Street shoots back.",
        "We don't do mercy. We do patrols. You're on the route.",
        "Check your six, V. We'll be there.",
        "Called in the whole squad for you. Feel special.",
        "Mission briefing was short: find V, end V.",
        "We hold this ground, and you're standing on it.",
        "Hope you like the sound of boots. Lots of them.",
        "Defend the neighbourhood. You're what we're defending it from."
      ];
      case n"Animals": return [
        "I can smell you from here, V. Fear smells sweet.",
        "Just shot another dose. Feeling strong enough to snap you.",
        "The pack's hungry. Guess who's on the menu.",
        "Every scar's got your name on it. See you soon.",
        "Lift, eat, hunt. Today's hunt is you.",
        "You hit like a pup. I hit like a truck.",
        "Gonna fold you in half and send you back to your fixer.",
        "Stronger every day. Today I'm strong enough for you.",
        "Juice is pumping. Veins are popping. Where are you?",
        "Predators don't warn their prey. I'm making an exception.",
        "You should've made sure. Next time I make sure.",
        "My muscles remember you. They want a rematch.",
        "Pacifica's a jungle, V. And I'm the top of the food chain.",
        "Heard your bones crack once. Want to hear it again.",
        "Pack's on the move. Don't bother hiding.",
        "Gym's closed. Training on you instead.",
        "I'm gonna break you so slow you'll thank me when it's done.",
        "Run if you want. I like the chase.",
        "Big hands, short temper, long memory.",
        "Bring a gun. Bring two. Won't matter."
      ];
      case n"VoodooBoys": return [
        "The Net whispered your address, V. We listened.",
        "The loa have no love for you tonight.",
        "Your ICE is paper. We'll walk right through.",
        "Every scar's got your name on it. See you soon.",
        "We see your every move. Your cams are ours now.",
        "Pacifica keeps its own justice. Yours arrives soon.",
        "Bonswa, V. Enjoy the quiet while it lasts.",
        "You should've made sure. Next time I make sure.",
        "Something old and hungry knows your name now.",
        "We hacked your optics once. Next time we fry them.",
        "Your daemons are all ours. Count your breaths.",
        "Beyond the Blackwall, they laugh at people like you.",
        "We don't chase. We wait in the wires until you're ready.",
        "The drums are beating for you, V.",
        "Your signal is weak. Your future is weaker.",
        "Check your cyberdeck. It belongs to us now.",
        "A spirit told me where you'll be. I believe it.",
        "You took something from us. The Net takes it back.",
        "Jacked in, locked on. Close your eyes if it helps.",
        "Every street light you pass, we're watching through."
      ];
      case n"Scavengers": return [
        "Your implants will fetch a good price. Coming to collect.",
        "Got a tub of ice with your name on it, V.",
        "You owe us parts. We know where to find them.",
        "Every scar's got your name on it. See you soon.",
        "Clinic's open, scalpels are sharp. You're next on the list.",
        "Nothing personal, V. Just business. Very personal business.",
        "You should've made sure. Next time I make sure.",
        "Your eyes, your arms, your kidneys. All sold already.",
        "Chop shop's got a slot free tonight. Guess who fills it.",
        "Market wants fresh chrome. Yours looks fresh.",
        "We take everything, V. Your gear, your parts, your name.",
        "Bought a cooler just for you.",
        "Big buyer wants a merc's heart. You're the merc.",
        "Hope you didn't spend much on your cyberware. We will.",
        "Run fast. Damaged goods sell for less.",
        "We'll be gentle with the chrome. Not with you.",
        "Gutter rats have long memories, V.",
        "Wrapping paper's ready. Just need the package.",
        "Every Scav in the city knows your blood type.",
        "Not a hunt. An inventory check."
      ];
      case n"TheMox": return [
        "You hurt one of ours. The Mox don't let that go.",
        "Lizzie raised us to protect our own. You're not protected.",
        "Every scar's got your name on it. See you soon.",
        "We look after the ones this city throws away. You're about to find out how.",
        "Thought we were just a bar crew? Think again.",
        "You should've made sure. Next time I make sure.",
        "Nobody lays a hand on our people. You did.",
        "Pink hair, steel nerves, long memory. Coming for you.",
        "We've dealt with worse than you, V. Way worse.",
        "Kabuki's got eyes everywhere. They all point to you.",
        "You picked the wrong girls to mess with.",
        "Justice in this town is DIY. We brought tools.",
        "One of ours is still healing. You won't get the chance.",
        "Mox stand together. You stand alone.",
        "We don't hunt for fun. You made it necessary.",
        "Lock your door. Won't help, but it's a nice try.",
        "Some debts get paid in eddies. Yours doesn't.",
        "You came into our house and broke things. Our turn.",
        "Better call someone who cares. We'll wait.",
        "The neon in Jig-Jig Street is brighter tonight. For you."
      ];
      case n"Wraiths": return [
        "Dust storm's coming, V. So are we.",
        "Engines are hot, tanks are full. Badlands rules from here on.",
        "Every scar's got your name on it. See you soon.",
        "Out here nobody hears you scream. In the city, nobody cares.",
        "You should've made sure. Next time I make sure.",
        "Gonna drag you behind the truck all the way to the desert.",
        "Bones in the sand tell stories. Yours will be short.",
        "We ride at dusk. You won't see the dawn.",
        "Raided bigger convoys than you, merc.",
        "Scrap and blood, that's how we pay our debts.",
        "Badlands taught me patience. City taught me rage.",
        "Smell the gas, V? That's us coming in hot.",
        "We'll leave what's left for the vultures.",
        "Sun's gonna bleach your skull nice and white.",
        "Desert never forgets who wronged it.",
        "Spikes on the tyres, iron on the hips. Here we come.",
        "We strip rigs to the frame. You're next.",
        "No law past the city line. No law tonight either.",
        "Wind's carrying your name. We're following it.",
        "Save your water. You'll be thirsty soon."
      ];
      case n"Barghest": return [
        "The Colonel's orders are clear. You're the objective.",
        "Dogtown's walls don't keep us in. They keep you trapped.",
        "Every scar's got your name on it. See you soon.",
        "Barghest doesn't forgive. Barghest finishes the job.",
        "Strike team assembled. Stand by for contact.",
        "You should've made sure. Next time I make sure.",
        "You crossed the wrong army, merc.",
        "We've fought real wars. You're a skirmish.",
        "Drones have your heat signature. We're inbound.",
        "Hold position if you like. We'll come to you.",
        "Insubordination has a price in Dogtown. So does you.",
        "Perimeter's tight, rounds are live. See you soon.",
        "You killed soldiers. Soldiers are coming back for you.",
        "Briefing done. Rules of engagement: wipe you out.",
        "Discipline wins wars, V. You'll lose this one.",
        "Kill confirmed is what I'll write. Soon.",
        "We march on your position. Try to make it interesting.",
        "Every Barghest boot knows your face.",
        "The Colonel wants a trophy. I volunteered.",
        "Last warning before contact. That's protocol."
      ];
      case n"Arasaka": return [
        "You have been reclassified as a liability. Correction in progress.",
        "The Company has approved your removal. Please remain where you are.",
        "Every scar's got your name on it. See you soon.",
        "Arasaka does not negotiate with assets that misbehave.",
        "Your file has been forwarded to my desk. I'm handling it personally.",
        "You should've made sure. Next time I make sure.",
        "Loyalty is rewarded. Interference is terminated.",
        "We have your movements logged to the second.",
        "Consider this a courtesy notice from Arasaka Security.",
        "The board doesn't know your name. I intend to keep it that way.",
        "Your interference has been quantified. The cost is you.",
        "A tactical team is en route. Compliance is irrelevant.",
        "Honour demands I deal with you myself.",
        "Saburo built this empire. You scratched it. We polish scratches out.",
        "Do not be alarmed by the AV overhead. It's for you.",
        "Your contract with this city expires tonight.",
        "Profits were down. Removing you is a write-off.",
        "We own the satellites you're standing under.",
        "This message is recorded for quality assurance. So is your death.",
        "Arasaka thanks you for your cooperation in advance."
      ];
      case n"Militech": return [
        "Target designated. Strike package authorised.",
        "Militech doesn't send letters, V. This is the exception.",
        "Every scar's got your name on it. See you soon.",
        "You damaged government-contracted assets. Penalty is you.",
        "Our sats have your position. Stay put, it's easier.",
        "You should've made sure. Next time I make sure.",
        "Defence contract says neutralise threats. You qualify.",
        "We field-tested this rifle on worse. Mostly.",
        "Operation codename is your name. Clever, huh?",
        "Mobilising a fire team. You'll know them by the noise.",
        "Collateral is pre-approved. Hope you're alone.",
        "Your threat assessment came back high. Flattering. Fatal.",
        "We'll file the after-action report over your body.",
        "Military-grade grudge, V. Only the best.",
        "Waiver signed, rounds loaded, ETA short.",
        "Shareholders like results. You're today's result.",
        "Coordinates locked. Drone's warming up.",
        "Stand down and it's quick. Fight and it's paperwork.",
        "This is not a drill. We already ran the drill on you.",
        "Mission parameters: find, fix, finish."
      ];
      case n"NCPD": return [
        "Warrant's out with your face on it, V. We're serving it personally.",
        "You shot at cops. Cops don't forget.",
        "Every scar's got your name on it. See you soon.",
        "Badge says protect and serve. Tonight it's just serve.",
        "Units dispatched to your location. Resist. Please.",
        "You should've made sure. Next time I make sure.",
        "Internal Affairs won't see what happens to you.",
        "This city has a lot of cops. Most of them want you.",
        "Sirens are for civilians. You get the quiet approach.",
        "Paperwork's already filled out. Just need the body.",
        "You put one of us in the hospital. You won't get that far.",
        "Read yourself your rights, V. Save me the time.",
        "We know your plate, your face and your fixer.",
        "MaxTac's busy. Lucky for you, I'm not.",
        "Off the record, this one's personal.",
        "Dispatch has you flagged. I volunteered.",
        "Code 3 to your address. Don't bother running.",
        "Last time you walked. This time you're carried.",
        "Hands where I can see them. Then I'll see them stop moving.",
        "We look after our own. You hurt our own."
      ];
    }
    return RNHuntTexts.Generic();
  }

  // The line for a sent text ("" never: a gang without a pool falls back on the generic lines).
  public static func Line(gang: CName, variant: Int32) -> String {
    let pool = RNHuntTexts.Lines(gang);
    let n = ArraySize(pool);
    return pool[((variant % n) + n) % n];
  }

  // A random line index from a pool of n, not one of recent (the gang's last few, newest first). If recent covers
  // the whole pool, any line will do.
  public static func Choose(n: Int32, recent: array<Int32>) -> Int32 {
    if n <= 0 {
      return 0;
    }
    let free: array<Int32>;
    let i = 0;
    while i < n {
      if !ArrayContains(recent, i) {
        ArrayPush(free, i);
      }
      i += 1;
    }
    if ArraySize(free) == 0 {
      return RandRange(0, n);
    }
    return free[RandRange(0, ArraySize(free))];
  }

  // Every nemesis faction has a full pool, no line empty or repeated within a gang, and a pick never repeats one of
  // the recent ones. Logs and returns the failures.
  public static func SelfTest() -> Int32 {
    let failed = 0;
    let sizes = "";
    for f in RNRules.NemesisFactions() {
      // Stored first: ArraySize straight on a call result reads an empty temporary (play test 22:21).
      let pool = RNHuntTexts.Lines(f);
      let n = ArraySize(pool);
      sizes += (StrLen(sizes) > 0 ? ", " : "") + NameToString(f) + " " + ToString(n);
      if n < RNHuntTexts.PoolSize() {
        RNLog("hunt texts self-test FAIL: " + NameToString(f) + " has " + ToString(n) + " lines, wants " + ToString(RNHuntTexts.PoolSize()));
        failed += 1;
      }
      let seen: array<String>;
      for l in pool {
        if StrLen(l) == 0 || ArrayContains(seen, l) {
          RNLog("hunt texts self-test FAIL: " + NameToString(f) + " has an empty or repeated line: \"" + l + "\"");
          failed += 1;
        }
        ArrayPush(seen, l);
      }
    }
    let k = 0;
    while k < 50 {
      let c = RNHuntTexts.Choose(20, [3, 7, 11]);
      if c == 3 || c == 7 || c == 11 || c < 0 || c >= 20 {
        failed += 1;
      }
      k += 1;
    }
    if RNHuntTexts.Choose(2, [0, 1]) > 1 {
      failed += 1;
    }
    RNLog("hunt texts self-test " + (failed == 0 ? "passed" : "FAILED " + ToString(failed)) + ": " + sizes);
    return failed;
  }
}
