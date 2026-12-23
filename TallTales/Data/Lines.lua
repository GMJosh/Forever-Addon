-- TallTales: the line bank. A telling is one opening, one middle and one ending of the same level.
-- Each list below is { Honest, Seasoned, Outrageous }. Keep at least two lines per level free of {placeholders}.
local addonName, ns = ...

local function Flatten(levels)
	local out = {}
	for lvl = 1, 3 do
		for _, text in ipairs(levels[lvl]) do
			out[#out + 1] = { lvl = lvl, text = text }
		end
	end
	return out
end

local RAW = {}

RAW.death = {
	openings = {
		{ "I'll not pretend it went well.", "I fell, and there's no dressing it up.", "It happened in {zone}.", "I met my end out in {zone}.", "Here's one I'm not proud of." },
		{ "Pull up a stool, for I have been to the other side.", "You're looking at someone who has died and complained about it.", "{zone} very nearly kept me for good.", "Let me tell you about the day {zone} got the better of me.", "I've seen the pale lady, and she looked busy." },
		{ "I have died so grandly that the bards wept.", "Listen close, for few return from where I went.", "The very skies over {zone} went black the day I fell.", "They still ring bells in {zone} for what happened to me.", "Death herself came down to collect me in person." },
	},
	middles = {
		{ "I misjudged the fight and paid for it.", "I took on more than I could handle.", "{foe} was the last thing I saw.", "I was too slow getting clear of {foe}.", "My strength gave out before the trouble did." },
		{ "I was holding my own right up until I wasn't.", "There were more of them than I'd care to count.", "{foe} fought dirtier than I expected, and I expected plenty.", "I had {foe} right where I wanted, or so I thought.", "My boots chose that moment to find the only loose stone." },
		{ "A hundred came at me, and I only dropped ninety-nine.", "I fought for three days and three nights without so much as a biscuit.", "{foe} stood taller than a watchtower and twice as mean.", "It took {foe} and every cousin in the family to bring me down.", "The ground opened, the sky fell, and somebody kicked my shin." },
	},
	endings = {
		{ "I walked back and carried on.", "I'll be more careful next time.", "Lesson learned.", "It was a long walk back.", "That's the whole of it." },
		{ "The spirit healer and I are on first-name terms now.", "I got up again, which is more than my pride did.", "If anyone asks, I was resting.", "I've had naps that hurt more. Not many.", "Buy me a drink and I'll show you where it smarts." },
		{ "Death sent me back, saying I was too much trouble.", "I arm-wrestled for my soul and won two falls out of three.", "I returned stronger, wiser, and frankly better looking.", "Even the graveyard stood to applaud as I left.", "And that, friends, is why the reaper avoids my eye." },
	},
}

RAW.escape = {
	openings = {
		{ "That was a near thing.", "I came very close to not being here.", "It was a narrow one out in {zone}.", "I only just made it out of {zone}.", "I'll tell you how close it got." },
		{ "Sit down, this one still makes my knees soft.", "I have never been so nearly a memory.", "{zone} had me by the collar.", "There's a patch of {zone} that almost became my address.", "You'd not believe how thin the thread was." },
		{ "I stood with one foot in the grave and the other on a banana peel.", "No living soul has come closer and lived to boast.", "All of {zone} held its breath for me.", "The crows of {zone} had already set the table.", "I was so near death it asked to borrow my cloak." },
	},
	middles = {
		{ "I had about {hp} in a hundred of my strength left.", "I was badly hurt and nearly out of tricks.", "{foe} very nearly had me.", "I barely stayed ahead of {foe}.", "Another blow would have finished it." },
		{ "I was down to {hp} parts in a hundred, and most of those were stubbornness.", "I had one boot and about a thimble of blood left.", "{foe} was already counting my coin.", "I could hear {foe} breathing and I wasn't sure I still was.", "My eyes had gone grey at the edges." },
		{ "I had a single drop of blood, and I was using it for thinking.", "Every bone was broken save one, and I fought with that one.", "{foe} swallowed me whole and I had to argue my way out.", "Thirteen of them surrounded me, all sworn friends of {foe}.", "My heart stopped twice and had to be reminded." },
	},
	endings = {
		{ "But I walked away.", "I sat down for a while afterwards.", "I won't chance that again.", "Luck was with me.", "And here I am." },
		{ "I've been generous to the gods ever since.", "I walked off like I'd planned it that way.", "My hands didn't stop shaking until supper.", "Skill, I call it. Others have other words.", "So yes, I will take that second drink." },
		{ "Then I won, using only a spoon and a stern look.", "They offered me a knighthood on the spot, and I declined out of modesty.", "I didn't even spill my drink.", "Death has since asked me for pointers.", "I've been unkillable ever since, on alternate days." },
	},
}

RAW.foe = {
	openings = {
		{ "I brought down a tough one.", "Here's a fight worth mentioning.", "I was out in {zone}.", "There was trouble in {zone}.", "I won a hard fight not long ago." },
		{ "Now this was a proper scrap.", "Some fights you remember in your shoulders.", "Folk in {zone} sleep easier, and you may thank me.", "I went walking in {zone} and came back a hero, near enough.", "Lean in, this one has teeth." },
		{ "Sing this one to your grandchildren.", "Never since the elder days has there been such a battle.", "The mountains of {zone} moved aside to watch.", "All {zone} had surrendered to the terror, all but me.", "Three kingdoms had given up before they thought to send me." },
	},
	middles = {
		{ "I fought {foe} and came out ahead.", "It was stronger than the usual sort, but it fell.", "{foe} put up a good fight.", "{foe} won't trouble anyone for a while.", "It took patience and a steady hand." },
		{ "{foe} came at me like a landslide with a grudge.", "It hit hard enough to loosen my teeth.", "I traded blows with {foe} until one of us got bored of living.", "The beast had eyes like coals and manners to match.", "Twice I thought I was finished, and once I was fairly sure." },
		{ "{foe} was the size of a chapel and spoke in thunder.", "I fought {foe} with one hand, the other holding my lunch.", "It had seven heads, or so it seemed from underneath.", "{foe} had eaten forty knights and was still peckish.", "Each of its blows split a boulder, and I caught most with my chin." },
	},
	endings = {
		{ "It was a good day's work.", "I was glad when it was over.", "That's one fewer to worry about.", "I earned my rest.", "Simple as that." },
		{ "I'd show you the scar, but we've only just met.", "I strolled off whistling, mostly in tune.", "And not one word of thanks from anyone.", "I've had harder fights, but only with innkeepers.", "You're welcome, all of you." },
		{ "The land has been naming children after me ever since.", "I finished it with a flick of the wrist and a clever remark.", "Its family sends me a basket every midwinter, out of respect.", "The ground is still shaking, if you put your ear to it.", "They wanted to crown me, but the hat didn't fit." },
	},
}

RAW.boss = {
	openings = {
		{ "We took down a big one.", "There was a proper battle.", "It was in {zone}.", "We went into {zone} with a purpose.", "Here's one for the record." },
		{ "Now here's a day that earned its ale.", "I have stood where lesser folk turned back.", "{zone} had a master, and we went to have words.", "Deep in {zone}, something needed dealing with.", "Gather round, this is one of the good ones." },
		{ "What I'm about to tell you has been sealed by royal decree.", "This is the battle the sculptors keep asking about.", "The doom of the whole world sat waiting in {zone}.", "When {zone} itself cried out for a champion, I answered.", "Armies had marched in there and none had marched out." },
	},
	middles = {
		{ "We faced {foe} and beat it.", "It was a long fight, and everyone did their part.", "{foe} fell in the end.", "We kept our heads against {foe}.", "It took care and good company." },
		{ "{foe} roared, and I'll admit I considered other careers.", "It threw everything at us, including some furniture.", "We were on our last breath when {foe} finally toppled.", "I held the line while the others remembered what to do.", "Half our number were flat on their backs and the other half were praying." },
		{ "{foe} blotted out the sun, indoors.", "I fought {foe} alone while my companions took notes.", "It had a sword longer than this whole tavern.", "{foe} called down fire, ice and an unkind word about my mother.", "I climbed its beard, hand over hand, to reach its nose." },
	},
	endings = {
		{ "We earned that victory.", "Everyone went home pleased.", "It was well done.", "I was proud to be there.", "And that settled it." },
		{ "We drank that night like we'd invented it.", "I'd say I carried the day, if the others weren't listening.", "Somebody cried, and it was only partly me.", "Ask my companions, though they tell it wrong.", "I still hear that roar when the soup boils." },
		{ "The bards have needed a second volume.", "I received the thanks of seven monarchs and one very old duck.", "With its last breath it asked for my autograph.", "They've moved the calendar to start from that day.", "And I did it all before breakfast." },
	},
}

RAW.treasure = {
	openings = {
		{ "I had a good find.", "Fortune smiled on me.", "I was in {zone} when I found it.", "Something turned up in {zone}.", "Look what came my way." },
		{ "Keep your voice down, I don't want this getting about.", "Some are born lucky, and some dig for it.", "{zone} gave up a secret to me.", "There I was in {zone}, minding everyone's business.", "You'll want to see this, though you may not touch." },
		{ "What I hold was lost for ten thousand years.", "Kings have gone to war over less.", "Beneath the oldest stone in {zone} it waited for me alone.", "A prophecy in {zone} spoke of someone with my exact chin.", "The heavens parted, and there it lay." },
	},
	middles = {
		{ "I got {item}.", "It's better than anything I had before.", "{item} is mine now.", "I came across {item}, quite by chance.", "It was a fine piece of luck." },
		{ "{item}, if you please, and not a scratch on it.", "I had to pry it loose from some very unwilling fingers.", "When I lifted {item}, the whole room went quiet.", "Three others had their eye on it, and two still aren't speaking to me.", "It practically leapt into my pack." },
		{ "{item} was guarded by nine dragons and a clerk.", "I swam a lake of fire to reach {item}.", "It glows so bright I've not needed a candle since.", "{item} chose me, and said so out loud.", "It was forged by giants from a fallen star, on a good day." },
	},
	endings = {
		{ "I'm pleased with it.", "It will serve me well.", "Not bad at all.", "I'll look after it.", "That's a good day." },
		{ "A merchant offered me a fortune, and I laughed, then thought about it.", "I sleep with it under the pillow, which is uncomfortable.", "Jealousy doesn't suit you, friend.", "I've polished it so often it's getting thinner.", "No, you can't hold it." },
		{ "Two empires have since sent envoys begging for it.", "I could buy this tavern with it, and the town beneath.", "Gazing on it cured my cousin of hiccups.", "The gods want it back, and I've told them to wait.", "It is priceless, though I'd hear an offer." },
	},
}

RAW.level = {
	openings = {
		{ "I've made some progress.", "I've been working hard.", "Something clicked for me in {zone}.", "Out in {zone} I came into my own.", "I've a small thing to celebrate." },
		{ "Raise your cup, for you're looking at a better fighter than yesterday's.", "I woke up this morning merely good.", "{zone} has made something of me.", "My time in {zone} has not been wasted.", "Notice anything different about me?" },
		{ "Today the world gained a legend.", "Lightning struck me, and it was lightning that got hurt.", "The elders of {zone} say none has ever grown so fast.", "A golden light filled {zone} from end to end.", "Trumpets sounded, and nobody could find the trumpeters." },
	},
	middles = {
		{ "I've reached level {level}, as the trainers reckon it.", "I'm stronger than I was.", "That makes {level} for me.", "All that practice is paying off.", "I can feel the difference." },
		{ "Level {level}, and I'm not even winded.", "My arms are thicker, or my sleeves are smaller.", "I count {level} now, which is more than some people at this table.", "Things that used to chase me now cross the road.", "I swung at a post and the post apologised." },
		{ "At level {level} I can hear fish thinking.", "I leapt clean over a barn, then went back for the second barn.", "They had to invent the number {level} just for me.", "I've grown so mighty that doors open out of fear.", "My shadow has gained a level of its own." },
	},
	endings = {
		{ "Onward from here.", "There's more to learn.", "It's a good feeling.", "I'll keep at it.", "So that's my news." },
		{ "The next round is on someone who admires me.", "I expect to be insufferable for a week.", "Do mind your manners around me now.", "My mother would be proud, or at least surprised.", "Stand back a little, I'm not used to it yet." },
		{ "The king has asked me to go easier on everyone.", "Statues are being discussed.", "Dragons have begun moving away, quietly.", "By next week I'll be a minor god.", "You may touch my elbow for luck, once." },
	},
}

ns.Lines = {}
for kind, slots in pairs(RAW) do
	ns.Lines[kind] = {
		openings = Flatten(slots.openings),
		middles = Flatten(slots.middles),
		endings = Flatten(slots.endings),
	}
end
