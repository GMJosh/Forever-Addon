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
		{ "I'll not pretend the day went well.", "I fell, and there's no sense pretending otherwise.", "This was out in {zone}.", "I met my end out in {zone}.", "Here's one I'm not proud of." },
		{ "Pull up a stool, for I have been to the other side.", "You're looking at someone who has died and lodged a complaint.", "{zone} very nearly kept me for good.", "Let me tell you about the day {zone} got the better of me.", "I've seen the pale lady, and she looked busy." },
		{ "I have died so grandly that the bards wept.", "Listen close, for few return from where I went.", "The very skies over {zone} went black the day I fell.", "They still ring bells in {zone} for what happened to me.", "Death herself came down to collect me in person." },
	},
	middles = {
		{ "I misjudged the fight and paid dearly.", "I took on more than I could handle.", "{foe} was the last thing I saw.", "I was too slow getting clear of {foe}.", "My strength gave out before the trouble did." },
		{ "I was holding my own right up until I wasn't.", "There were more of them than I'd care to count.", "{foe} fought dirtier than I expected, and I expected plenty.", "I had {foe} right where I wanted, or so I thought.", "My boots chose that moment to find the only loose stone." },
		{ "A hundred came at me, and I only dropped ninety-nine.", "I fought for three days and three nights without so much as a biscuit.", "{foe} stood taller than a watchtower and twice as mean.", "Bringing me down took {foe} and every cousin in the family.", "The ground opened, the sky fell, and somebody kicked my shin." },
	},
	endings = {
		{ "I walked back and carried on.", "I'll be more careful next time.", "Lesson learned.", "The walk back was long.", "That's the whole tale." },
		{ "The spirit healer and I are on first-name terms now.", "I got up again, which is more than my pride did.", "If anyone asks, I was resting.", "I've had naps that hurt more. Not many.", "Buy me a drink and I'll show you where I still smart." },
		{ "Death sent me back, saying I was too much trouble.", "I arm-wrestled for my soul and won two falls out of three.", "I returned stronger, wiser, and frankly better looking.", "Even the graveyard stood to applaud as I left.", "And that, friends, is why the reaper avoids my eye." },
	},
}

RAW.escape = {
	openings = {
		{ "That was a near thing.", "I came very close to not being here.", "I had a narrow one out in {zone}.", "I only just got out of {zone}.", "I'll tell you how close I came." },
		{ "Sit down, this one still makes my knees soft.", "I have never been so nearly a memory.", "{zone} had me by the collar.", "There's a patch of {zone} that almost became my address.", "You'd not believe how thin the thread was." },
		{ "I stood with one foot in the grave and the other on a banana peel.", "No living soul has come closer and lived to boast.", "All of {zone} stopped breathing for me.", "The crows of {zone} had already set the table.", "I was so near death that death asked to borrow my cloak." },
	},
	middles = {
		{ "I had about {hp} in a hundred of my strength left.", "I was badly hurt and nearly out of tricks.", "{foe} very nearly had me.", "I barely stayed ahead of {foe}.", "Another blow would have finished me." },
		{ "I was down to {hp} parts in a hundred, and most of those were stubbornness.", "I had one boot and about a thimble of blood left.", "{foe} was already counting my coin.", "I could hear {foe} breathing and I wasn't sure I still was.", "My eyes had gone grey at the edges." },
		{ "I had a single drop of blood, and I was using that drop for thinking.", "Every bone was broken save one, and I fought with that one.", "{foe} swallowed me whole and I had to argue my way out.", "Thirteen of them surrounded me, all sworn friends of {foe}.", "My heart stopped twice and had to be reminded." },
	},
	endings = {
		{ "But I walked away.", "I sat down for a while afterwards.", "I won't chance that again.", "Luck was with me.", "And here I am." },
		{ "I've been generous to the gods ever since.", "I walked off like that was the plan all along.", "My hands didn't stop shaking until supper.", "Skill, I say. Others have other words.", "So yes, I will take that second drink." },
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
		{ "I fought {foe} and came out ahead.", "{foe} was stronger than the usual sort, but fell all the same.", "{foe} put up a good fight.", "{foe} won't trouble anyone for a while.", "Beating {foe} took patience and a steady hand.", "The fight was hard, and I stayed on my feet.", "I needed patience and a steady hand." },
		{ "{foe} came at me like a landslide with a grudge.", "{foe} hit hard enough to loosen my teeth.", "I traded blows with {foe} until one of us got bored of living.", "{foe} had eyes like coals and manners to match.", "Twice I thought I was finished, and once I was fairly sure.", "My arms still ache from all that swinging." },
		{ "{foe} was the size of a chapel and spoke in thunder.", "I fought {foe} with one hand, the other holding my lunch.", "{foe} had seven heads, or so I counted from underneath.", "{foe} had eaten forty knights and was still peckish.", "Each blow from {foe} split a boulder, and I caught most with my chin.", "I fought with one hand, the other holding my lunch.", "Boulders split all around, and I caught most with my chin." },
	},
	endings = {
		{ "A good day's work, all told.", "I was glad when the fight was over.", "That's one fewer to worry about.", "I earned my rest.", "Simple as that." },
		{ "I'd show you the scar, but we've only just met.", "I strolled off whistling, mostly in tune.", "And not one word of thanks from anyone.", "I've had harder fights, but only with innkeepers.", "You're welcome, all of you." },
		{ "The land has been naming children after me ever since.", "I finished {foe} with a flick of the wrist and a clever remark.", "The family of {foe} sends me a basket every midwinter, out of respect.", "Put your ear down and you'll feel the ground still shaking.", "They wanted to crown me, but the hat didn't fit." },
	},
}

RAW.boss = {
	openings = {
		{ "We took down a big one.", "There was a proper battle.", "This was out in {zone}.", "We went into {zone} with a purpose.", "Here's one for the record." },
		{ "Now here's a day worth a round of ale.", "I have stood where lesser folk turned back.", "{zone} had a master, and we went to have words.", "Deep in {zone}, something needed dealing with.", "Gather round, this is one of the good ones." },
		{ "What I'm about to tell you has been sealed by royal decree.", "This is the battle the sculptors keep asking about.", "The doom of the whole world sat waiting in {zone}.", "When {zone} itself cried out for a champion, I answered.", "Armies had marched in there and none had marched out." },
	},
	middles = {
		{ "We faced {foe} and won.", "The fight was long, and everyone did their part.", "{foe} fell in the end.", "We kept our heads against {foe}.", "Victory took care and good company." },
		{ "{foe} roared, and I'll admit I considered other careers.", "{foe} threw everything at us, including some furniture.", "We were on our last breath when {foe} finally toppled.", "I held the line while the others remembered what to do.", "Half our number were flat on their backs and the other half were praying." },
		{ "{foe} blotted out the sun, indoors.", "I fought {foe} alone while my companions took notes.", "{foe} had a sword longer than this whole tavern.", "{foe} called down fire, ice and an unkind word about my mother.", "I climbed the beard of {foe}, hand over hand, to reach the nose.", "Fire and ice rained down, and somebody insulted my mother.", "The floor cracked from one end of the hall to the other." },
	},
	endings = {
		{ "We earned that victory.", "Everyone went home pleased.", "The job was well done.", "I was proud to be there.", "And that settled matters." },
		{ "We drank that night like we'd invented ale.", "I'd say I carried the day, if the others weren't listening.", "Somebody cried, and only some of the tears were mine.", "Ask my companions, though they remember wrong.", "I still hear that roar when the soup boils." },
		{ "The bards have needed a second volume.", "I received the thanks of seven monarchs and one very old duck.", "With a last breath, {foe} asked for my autograph.", "They've moved the calendar to start from that day.", "And all before breakfast." },
	},
}

RAW.treasure = {
	openings = {
		{ "I had a good find.", "Fortune smiled on me.", "I made the find in {zone}.", "Something turned up in {zone}.", "Look what came my way." },
		{ "Keep your voice down, I don't want this getting about.", "Some are born lucky, and some dig for luck.", "{zone} gave up a secret to me.", "There I was in {zone}, minding everyone's business.", "You'll want to see this, though you may not touch." },
		{ "What I hold was lost for ten thousand years.", "Kings have gone to war over less.", "Beneath the oldest stone in {zone}, {item} waited for me alone.", "A prophecy in {zone} spoke of someone with my exact chin.", "The heavens parted, and a light fell right at my feet." },
	},
	middles = {
		{ "I got {item}.", "{item} beats anything I had before.", "{item} is mine now.", "I came across {item}, quite by chance.", "A fine piece of luck, that was.", "I could hardly believe my eyes." },
		{ "{item}, if you please, and not a scratch to be found.", "I had to pry {item} loose from some very unwilling fingers.", "When I lifted {item}, the whole room went quiet.", "Three others had an eye on the same prize, and two still aren't speaking to me.", "{item} practically leapt into my pack.", "The whole room went quiet when I picked up my prize." },
		{ "{item} was guarded by nine dragons and a clerk.", "I swam a lake of fire to reach {item}.", "{item} glows so bright I've not needed a candle since.", "{item} chose me, and said so out loud.", "{item} was forged by giants from a fallen star, on a good day.", "The climb down alone took me a month.", "Nine dragons stood guard, and a clerk." },
	},
	endings = {
		{ "I'm well pleased.", "{item} will serve me well.", "Not bad at all.", "I'll take good care of {item}.", "That's a good day." },
		{ "A merchant offered me a fortune for {item}, and I laughed, then thought the offer over.", "I sleep with {item} under the pillow, which is uncomfortable.", "Jealousy doesn't suit you, friend.", "I've polished {item} so often the shine is wearing thin.", "No, you can't hold {item}.", "I've not stopped grinning since." },
		{ "Two empires have since sent envoys begging for {item}.", "{item} could buy this tavern, and the town beneath.", "One look cured my cousin of hiccups.", "The gods want {item} back, and I've told them to wait.", "{item} is priceless, though I'd hear an offer.", "Poets have been sent for." },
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

RAW.title = {
	openings = {
		{ "I've earned a name for myself.", "Here's some honest news.", "A long job is finally done.", "I finished what I set out to do.", "There's a new word beside my name." },
		{ "You may address me properly from now on.", "Sit up, you're in titled company.", "All those errands have paid off at last.", "I've walked until my boots begged for mercy.", "Some folk inherit a title, but I earned mine." },
		{ "Kneel, or at least shift your chair.", "Heralds have been wearing out their voices.", "History was made, and I happened to be holding the quill.", "Never has one pair of boots covered so much ground.", "The realm has run short of honours to give me." },
	},
	middles = {
		{ "I am now {title}.", "They call me {title}.", "{title}: that's mine now.", "Every last errand is done.", "No task was left waiting." },
		{ "You're looking at the one and only {title}.", "{title}, and I have the blisters to prove every word.", "From today I answer to {title}.", "I did every favour anyone could think to ask.", "I fetched, carried and fought until the list ran dry." },
		{ "Bow to {title}, conqueror of every errand ever spoken.", "{title} is carved on mountains for all to read.", "Ten thousand grateful souls hailed me as {title}.", "I completed every task in the land, and several not yet thought of.", "Children for miles around can recite my deeds." },
	},
	endings = {
		{ "I'm proud of that.", "A fine day.", "Onward to the next.", "That was long in the making.", "I'll drink to that." },
		{ "Autographs are a copper each.", "Do try not to stare.", "My head fits through the door, just.", "I expect the good chair from now on.", "Nobody has bought me a drink yet, which seems an oversight." },
		{ "Three kings have asked to borrow my boots.", "The sun rose early to congratulate me.", "Statues are going up faster than the masons can cope.", "I am told the stars have been rearranged in my honour.", "Modesty alone keeps me from mentioning more." },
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
