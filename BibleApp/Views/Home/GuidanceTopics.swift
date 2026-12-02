//
//  GuidanceTopics.swift
//  Bible for Moms
//
//  The hand-written topics behind "What are you carrying today?".
//  Verses are stored as references only. The exact KJV words are
//  always loaded from the app's own Bible files, so a verse can never be wrong.
//
//  To add a topic: copy one block, give it a new id, and fill it in.
//

import Foundation

struct VerseRef: Hashable {
    let book: String      // must match the Bible file name, e.g. "Psalms", "1 Corinthians"
    let chapter: Int
    let from: Int
    let to: Int

    init(_ book: String, _ chapter: Int, _ from: Int, _ to: Int? = nil) {
        self.book = book
        self.chapter = chapter
        self.from = from
        self.to = to ?? from
    }

    var label: String {
        let name = book == "Psalms" ? "Psalm" : book
        return from == to ? "\(name) \(chapter):\(from)" : "\(name) \(chapter):\(from)-\(to)"
    }
}

struct GuidanceTopic: Identifiable, Hashable {
    let id: String
    let title: String          // "Anger and losing my temper"
    let subtitle: String       // one short line under the title
    let keywords: [String]     // lowercase words or phrases she might type
    let word: String           // a short word for her, 2 or 3 sentences
    let verses: [VerseRef]
    let prayer: String
    let smallThing: String
    let journeyID: String?     // e.g. "anger_moms"
    let nextRead: VerseRef?
    let nextReadLabel: String  // "Slow to wrath"
    let related: [String]      // other topic ids
}

enum GuidanceTopics {

    /// Shown under the search field. Tapping one runs that search.
    static let starters = ["I'm exhausted", "Mom guilt", "I yelled today", "Can't sleep", "Lonely", "Far from God"]

    static func topic(_ id: String) -> GuidanceTopic? { all.first { $0.id == id } }

    /// Used when nothing matches what she typed.
    static let general = GuidanceTopic(
        id: "general", title: "Whatever you're carrying", subtitle: "God wants all of it",
        keywords: [],
        word: "You don't need the perfect words. God already knows what's on your heart, and He is not tired of hearing from you.",
        verses: [VerseRef("Psalms", 62, 8), VerseRef("Matthew", 11, 28), VerseRef("Philippians", 4, 6, 7)],
        prayer: "Lord, I'm not even sure how to say it. You know what I'm carrying today. I give it to You. Hold me and help me. Amen.",
        smallThing: "Take three slow breaths and say, \"God, You have this.\"",
        journeyID: "encouragement_moms", nextRead: VerseRef("1 Peter", 5, 7), nextReadLabel: "He cares for you",
        related: ["exhausted", "overwhelmed", "anxious", "lonely"])

    static let all: [GuidanceTopic] = [
        GuidanceTopic(
            id: "anger", title: "Anger and losing my temper", subtitle: "When you snap at the people you love",
            keywords: ["yell", "yelled", "yelling", "scream", "screamed", "shout", "angry", "anger", "mad", "temper", "snap", "snapped", "lost it", "rage", "furious", "frustrated", "irritated", "short fuse"],
            word: "Losing your temper doesn't make you a bad mom. It makes you a tired one. God isn't done with you, and neither is this day.",
            verses: [VerseRef("Lamentations", 3, 22, 23), VerseRef("Proverbs", 15, 1), VerseRef("Psalms", 103, 13, 14)],
            prayer: "Lord, I snapped again and I'm sorry. Thank You that Your mercy is new right now. Give me a soft answer next time, and help me make it right with my kids. Amen.",
            smallThing: "Kneel down to their eye level and say, \"I'm sorry I yelled. I love you.\"",
            journeyID: "anger_moms", nextRead: VerseRef("James", 1, 19, 20), nextReadLabel: "Slow to wrath",
            related: ["guilt", "patience", "exhausted", "forgiveself"]),

        GuidanceTopic(
            id: "guilt", title: "Mom guilt", subtitle: "When you feel you've failed",
            keywords: ["guilt", "guilty", "failed", "failing", "bad mom", "terrible mom", "worst mom", "ruin", "ruining", "messed up", "mess up", "regret", "ashamed", "shame"],
            word: "The guilt you feel shows how much you love them. But God doesn't hand you shame. He hands you grace, and there is enough for today.",
            verses: [VerseRef("Romans", 8, 1), VerseRef("Psalms", 103, 12), VerseRef("2 Corinthians", 12, 9)],
            prayer: "Father, I keep replaying what I did wrong. Thank You that there is no condemnation in Jesus. Help me receive Your grace and give it to myself too. Amen.",
            smallThing: "Write down one thing you did right today. Just one.",
            journeyID: "assurance_moms", nextRead: VerseRef("Isaiah", 43, 18, 19), nextReadLabel: "A new thing",
            related: ["forgiveself", "notenough", "anger"]),

        GuidanceTopic(
            id: "notenough", title: "Not a good enough mom", subtitle: "When you feel you're falling short",
            keywords: ["not enough", "not good enough", "inadequate", "can't do this", "cant do this", "not cut out", "useless", "doing it wrong", "doing everything wrong", "bad at"],
            word: "God didn't give your children a perfect mom. He gave them you, on purpose. Where you run out, He fills in.",
            verses: [VerseRef("2 Corinthians", 12, 9), VerseRef("Philippians", 4, 13), VerseRef("Psalms", 139, 14)],
            prayer: "Lord, I feel like I'm not enough today. Thank You that You are. Fill in the gaps I can't fill, and help me see myself the way You see me. Amen.",
            smallThing: "Tell one of your kids one thing you love about being their mom.",
            journeyID: "assurance_moms", nextRead: VerseRef("Isaiah", 40, 11), nextReadLabel: "He gently leads",
            related: ["guilt", "comparison", "exhausted"]),

        GuidanceTopic(
            id: "exhausted", title: "Exhausted and worn out", subtitle: "When you have nothing left",
            keywords: ["tired", "exhausted", "exhaustion", "worn out", "drained", "no energy", "running on empty", "weary", "wiped", "fatigue", "can't keep going", "so tired"],
            word: "You've been pouring out all day. It's okay to be empty. God doesn't need you strong. He wants to be your strength.",
            verses: [VerseRef("Isaiah", 40, 29, 31), VerseRef("Matthew", 11, 28, 30), VerseRef("Psalms", 23, 1, 3)],
            prayer: "God, I'm so tired. I have nothing left to give. Be my strength for the next hour, and the next one after that. Help me rest in You. Amen.",
            smallThing: "Sit down for five minutes with a glass of water. No phone, no tasks.",
            journeyID: "rest_moms", nextRead: VerseRef("Psalms", 127, 2), nextReadLabel: "He gives His beloved sleep",
            related: ["overwhelmed", "burnout", "sleep"]),

        GuidanceTopic(
            id: "overwhelmed", title: "Overwhelmed", subtitle: "When it's all too much",
            keywords: ["overwhelmed", "too much", "drowning", "can't cope", "cant cope", "falling apart", "chaos", "so much to do", "breaking down", "can't handle"],
            word: "You don't have to carry the whole day at once. Just this next hour. God is already holding the rest.",
            verses: [VerseRef("Psalms", 61, 2), VerseRef("Matthew", 6, 34), VerseRef("Isaiah", 41, 10)],
            prayer: "Lord, it's too much. Lead me to the rock that is higher than I. Show me just the one next thing, and help me let the rest wait. Amen.",
            smallThing: "Pick the one most important thing today. Let the rest go.",
            journeyID: "overwhelmed_moms", nextRead: VerseRef("Philippians", 4, 6, 7), nextReadLabel: "Peace that passeth understanding",
            related: ["exhausted", "anxious", "stress"]),

        GuidanceTopic(
            id: "burnout", title: "Burnout", subtitle: "When you've been running too long",
            keywords: ["burnout", "burned out", "burnt out", "numb", "don't care anymore", "going through the motions", "empty"],
            word: "Burnout isn't weakness. It's a sign you've been giving for a long time without being filled. God wants to fill you again.",
            verses: [VerseRef("Galatians", 6, 9), VerseRef("Matthew", 11, 28), VerseRef("2 Corinthians", 4, 16)],
            prayer: "Father, I'm running on empty. Renew me day by day. Show me where to rest and who can help me carry this. Amen.",
            smallThing: "Ask one person for help with one thing today.",
            journeyID: "burnout_moms", nextRead: VerseRef("Isaiah", 40, 31), nextReadLabel: "Wings as eagles",
            related: ["exhausted", "overwhelmed", "stress"]),

        GuidanceTopic(
            id: "anxious", title: "Anxious and worried", subtitle: "When your mind won't stop",
            keywords: ["anxious", "anxiety", "worry", "worried", "worrying", "panic", "nervous", "overthinking", "racing thoughts", "what if", "on edge"],
            word: "Your mind is racing because you care so much. You can set the what-ifs down. God is already in tomorrow.",
            verses: [VerseRef("Philippians", 4, 6, 7), VerseRef("1 Peter", 5, 7), VerseRef("Psalms", 56, 3)],
            prayer: "Lord, my heart is racing. I give You every what-if. Guard my heart and mind with Your peace. I trust You. Amen.",
            smallThing: "Breathe in for four counts, out for six. Do it three times.",
            journeyID: "worry_moms", nextRead: VerseRef("Matthew", 6, 34), nextReadLabel: "Take no thought for tomorrow",
            related: ["fear", "future", "sleep"]),

        GuidanceTopic(
            id: "fear", title: "Scared", subtitle: "When fear takes over",
            keywords: ["scared", "afraid", "fear", "frightened", "terrified", "dread"],
            word: "Fear is loud, but it doesn't get the last word. You are not facing this alone. God is right here with you.",
            verses: [VerseRef("Isaiah", 41, 10), VerseRef("Joshua", 1, 9), VerseRef("Psalms", 27, 1)],
            prayer: "God, I'm scared. Hold me with Your right hand. Be my light and my strength, and help me be brave today. Amen.",
            smallThing: "Say out loud, \"God is with me right now.\"",
            journeyID: "fear_moms", nextRead: VerseRef("2 Timothy", 1, 7), nextReadLabel: "Not a spirit of fear",
            related: ["anxious", "courage", "future"]),

        GuidanceTopic(
            id: "sleep", title: "Can't sleep", subtitle: "For the long nights",
            keywords: ["sleep", "can't sleep", "cant sleep", "insomnia", "awake", "up all night", "3am", "night feed", "no sleep", "sleepless"],
            word: "The house is quiet and your mind is loud. God never sleeps, so you can. Hand Him the night.",
            verses: [VerseRef("Psalms", 4, 8), VerseRef("Psalms", 127, 2), VerseRef("Psalms", 121, 3, 4)],
            prayer: "Father, You never sleep, so I can. I lay down this day and my family in Your hands. Quiet my mind and give me rest. Amen.",
            smallThing: "Put your phone face down after this, and breathe slowly.",
            journeyID: "sleepless_nights_moms", nextRead: VerseRef("Proverbs", 3, 24), nextReadLabel: "Thy sleep shall be sweet",
            related: ["anxious", "exhausted", "newborn"]),

        GuidanceTopic(
            id: "lonely", title: "Lonely", subtitle: "When no one sees you",
            keywords: ["lonely", "alone", "isolated", "no friends", "no one", "nobody", "invisible", "unseen", "left out", "by myself"],
            word: "Motherhood can be so lonely, even in a full house. You are seen. God sees every quiet thing you do.",
            verses: [VerseRef("Deuteronomy", 31, 8), VerseRef("Hebrews", 13, 5), VerseRef("Psalms", 68, 6)],
            prayer: "Jesus, I feel so alone. Thank You that You are right here with me. Send me a friend, and be my friend today. Amen.",
            smallThing: "Text one friend, \"Thinking of you today.\"",
            journeyID: "encouragement_moms", nextRead: VerseRef("Psalms", 139, 9, 10), nextReadLabel: "Even there",
            related: ["sad", "fargod", "marriage"]),

        GuidanceTopic(
            id: "sad", title: "Sad and low", subtitle: "When the heaviness won't lift",
            keywords: ["sad", "down", "depressed", "depression", "low", "crying", "cry", "hopeless", "heavy", "dark", "blue", "postpartum", "ppd", "miserable"],
            word: "You don't have to pretend you're fine. God is close to the brokenhearted, and that includes you, right now.",
            verses: [VerseRef("Psalms", 34, 18), VerseRef("Psalms", 42, 11), VerseRef("Psalms", 30, 5)],
            prayer: "Lord, I feel so low. Stay close to me. Lift this heaviness, and lead me to the people and help I need. Amen.",
            smallThing: "Tell one person you trust how you're really doing.",
            journeyID: "depression_moms", nextRead: VerseRef("Psalms", 40, 1, 2), nextReadLabel: "Out of the horrible pit",
            related: ["lonely", "hope", "exhausted"]),

        GuidanceTopic(
            id: "grief", title: "Grief and loss", subtitle: "When you're missing someone",
            keywords: ["grief", "grieving", "loss", "lost my", "died", "death", "passed away", "funeral", "miss my", "mourning"],
            word: "Grief is love with nowhere to go. You can bring all of it to God. He is gentle with broken hearts.",
            verses: [VerseRef("Psalms", 147, 3), VerseRef("Matthew", 5, 4), VerseRef("Revelation", 21, 4)],
            prayer: "Father, it hurts so much. Heal my broken heart. Comfort me today, and hold the one I miss. Amen.",
            smallThing: "Light a candle or say their name out loud today.",
            journeyID: "grief_moms", nextRead: VerseRef("2 Corinthians", 1, 3, 4), nextReadLabel: "The God of all comfort",
            related: ["sad", "miscarriage", "hope"]),

        GuidanceTopic(
            id: "miscarriage", title: "Miscarriage", subtitle: "For the baby you carried",
            keywords: ["miscarriage", "miscarried", "lost the baby", "lost my baby", "lost a baby", "stillbirth", "stillborn", "pregnancy loss"],
            word: "Your baby was real and your love was real. God holds every tear you cry, and He holds your little one too.",
            verses: [VerseRef("Psalms", 34, 18), VerseRef("Psalms", 56, 8), VerseRef("Revelation", 21, 4)],
            prayer: "Lord, my arms feel so empty. Hold me close. Thank You that You keep every tear. Comfort me in this pain. Amen.",
            smallThing: "Write your baby's name, or a few words to them, somewhere safe.",
            journeyID: "miscarriage_moms", nextRead: VerseRef("Psalms", 147, 3), nextReadLabel: "He healeth the broken",
            related: ["grief", "infertility", "sad"]),

        GuidanceTopic(
            id: "infertility", title: "Waiting for a baby", subtitle: "For the long, hard wait",
            keywords: ["infertility", "infertile", "trying to conceive", "ttc", "can't get pregnant", "cant get pregnant", "ivf", "waiting for a baby", "want a baby", "negative test"],
            word: "Waiting is one of the hardest places to be. God sees your longing. Your story is not forgotten.",
            verses: [VerseRef("1 Samuel", 1, 27), VerseRef("Psalms", 113, 9), VerseRef("Psalms", 27, 14)],
            prayer: "Father, I'm so tired of waiting. You see my longing. Give me strength for today and peace while I wait on You. Amen.",
            smallThing: "Do one kind thing for your body today: a walk, a meal, a rest.",
            journeyID: "infertility_moms", nextRead: VerseRef("Habakkuk", 2, 3), nextReadLabel: "Wait for it",
            related: ["waiting", "hope", "sad"]),

        GuidanceTopic(
            id: "pregnancy", title: "Pregnancy", subtitle: "For you and the little one",
            keywords: ["pregnant", "pregnancy", "expecting", "baby bump", "due date", "labor", "labour", "birth", "trimester", "morning sickness"],
            word: "God is knitting your baby together right now. He is also holding you, every step of the way.",
            verses: [VerseRef("Psalms", 139, 13, 14), VerseRef("Isaiah", 41, 10), VerseRef("Jeremiah", 1, 5)],
            prayer: "Lord, thank You for this little life. Keep my baby safe and keep my heart calm. Help me trust You with every day ahead. Amen.",
            smallThing: "Put your hand on your belly and pray one blessing over your baby.",
            journeyID: "babies_moms", nextRead: VerseRef("Isaiah", 40, 11), nextReadLabel: "Those that are with young",
            related: ["fear", "newborn", "anxious"]),

        GuidanceTopic(
            id: "newborn", title: "New baby days", subtitle: "For the blur of the first months",
            keywords: ["newborn", "new baby", "new mom", "breastfeeding", "nursing", "colic", "baby won't stop crying", "postpartum recovery", "feeding", "fourth trimester"],
            word: "These days are a blur, and you are doing more than you know. God gently leads moms with little ones.",
            verses: [VerseRef("Isaiah", 40, 11), VerseRef("Psalms", 127, 3), VerseRef("Lamentations", 3, 22, 23)],
            prayer: "Father, I'm learning as I go and I'm so tired. Gently lead me. Help me enjoy this little one, even in the hard hours. Amen.",
            smallThing: "Ask someone to hold the baby while you shower or nap.",
            journeyID: "babies_moms", nextRead: VerseRef("Psalms", 121, 3, 4), nextReadLabel: "He will not slumber",
            related: ["sleep", "exhausted", "notenough"]),

        GuidanceTopic(
            id: "marriage", title: "My marriage", subtitle: "When things feel hard at home",
            keywords: ["husband", "marriage", "married", "spouse", "partner", "fight", "fighting", "argue", "argument", "divorce", "distant", "disconnected"],
            word: "Marriage with kids is hard, and distance can creep in. God can soften two hearts at once, starting with yours today.",
            verses: [VerseRef("Ephesians", 4, 2, 3), VerseRef("Ecclesiastes", 4, 12), VerseRef("1 Corinthians", 13, 4, 5)],
            prayer: "Lord, bless my marriage. Soften our hearts toward each other. Help me show patience and love today, and bring us closer. Amen.",
            smallThing: "Send your husband one kind text today.",
            journeyID: "family_moms", nextRead: VerseRef("Colossians", 3, 13), nextReadLabel: "Forbearing one another",
            related: ["forgiveother", "lonely", "anger"]),

        GuidanceTopic(
            id: "child", title: "Worried about my child", subtitle: "When you can't fix it for them",
            keywords: ["my son", "my daughter", "my child", "my kid", "my kids", "teenager", "toddler", "struggling child", "school", "bullied", "rebellious", "won't listen", "behavior", "behaviour", "tantrum"],
            word: "You love them so much it hurts. You can't control every part of their life, but you can place them in God's hands.",
            verses: [VerseRef("Isaiah", 54, 13), VerseRef("Proverbs", 22, 6), VerseRef("Psalms", 127, 1)],
            prayer: "Father, I give You my child. Protect them, guide them, and draw them close to You. Give me wisdom to love them well. Amen.",
            smallThing: "Pray one short blessing over your child tonight.",
            journeyID: "children_moms", nextRead: VerseRef("Deuteronomy", 6, 6, 7), nextReadLabel: "Teach them diligently",
            related: ["patience", "anxious", "wisdom"]),

        GuidanceTopic(
            id: "patience", title: "Patience", subtitle: "For the long days with little ones",
            keywords: ["patience", "patient", "impatient", "losing patience", "short tempered", "long day", "whining", "testing me"],
            word: "Patience isn't something you have to squeeze out of yourself. It grows as you lean on God, one moment at a time.",
            verses: [VerseRef("Galatians", 5, 22, 23), VerseRef("Colossians", 3, 12), VerseRef("Romans", 12, 12)],
            prayer: "Lord, grow patience in me. When I want to snap, help me pause. Fill me with Your gentleness today. Amen.",
            smallThing: "Before you answer next time, take one slow breath.",
            journeyID: "peace_moms", nextRead: VerseRef("James", 1, 4), nextReadLabel: "Let patience have her work",
            related: ["anger", "exhausted", "child"]),

        GuidanceTopic(
            id: "forgiveself", title: "Forgiving myself", subtitle: "When you can't let it go",
            keywords: ["forgive myself", "can't forgive myself", "hate myself", "my fault", "blame myself", "sorry for"],
            word: "God has already forgiven you. You are allowed to stop punishing yourself. His grace is bigger than your worst day.",
            verses: [VerseRef("1 John", 1, 9), VerseRef("Psalms", 103, 12), VerseRef("Isaiah", 1, 18)],
            prayer: "Father, I keep holding this against myself. Thank You for forgiving me. Help me let it go and walk in Your grace. Amen.",
            smallThing: "Say out loud, \"I am forgiven.\"",
            journeyID: "forgiveness_moms", nextRead: VerseRef("Micah", 7, 19), nextReadLabel: "Into the depths of the sea",
            related: ["guilt", "anger", "notenough"]),

        GuidanceTopic(
            id: "forgiveother", title: "Forgiving someone", subtitle: "When someone hurt you",
            keywords: ["forgive", "hurt me", "betrayed", "resent", "resentment", "bitter", "grudge", "can't let go", "they hurt"],
            word: "Forgiving isn't saying it was okay. It's handing the hurt to God so it stops hurting you.",
            verses: [VerseRef("Colossians", 3, 13), VerseRef("Ephesians", 4, 32), VerseRef("Matthew", 6, 14)],
            prayer: "Lord, this hurt is heavy. I don't feel ready, but I want to forgive. Help me hand it to You, and heal my heart. Amen.",
            smallThing: "Write down the hurt, then pray over it and tear it up.",
            journeyID: "forgiveness_moms", nextRead: VerseRef("Luke", 6, 37), nextReadLabel: "Forgive, and ye shall be forgiven",
            related: ["marriage", "anger", "sad"]),

        GuidanceTopic(
            id: "fargod", title: "Far from God", subtitle: "When faith feels thin",
            keywords: ["far from god", "distant from god", "can't feel god", "doubt", "doubting", "faith", "lost my faith", "don't pray", "haven't prayed", "god feels far", "where is god", "spiritual"],
            word: "Even reaching for Him right now is a step toward Him. God hasn't moved. He is running to meet you.",
            verses: [VerseRef("James", 4, 8), VerseRef("Jeremiah", 29, 13), VerseRef("Luke", 15, 20)],
            prayer: "God, I feel so far from You. Draw near to me as I draw near to You. Help me find You again, starting today. Amen.",
            smallThing: "Read one psalm tonight. Psalm 23 is a good place to start.",
            journeyID: "faith_moms", nextRead: VerseRef("Psalms", 145, 18), nextReadLabel: "Nigh unto all that call",
            related: ["prayer", "lonely", "hope"]),

        GuidanceTopic(
            id: "money", title: "Money worries", subtitle: "When the bills keep coming",
            keywords: ["money", "bills", "debt", "broke", "afford", "rent", "mortgage", "job", "lost my job", "finances", "financial", "paycheck"],
            word: "Money stress is so heavy for a mom. God knows exactly what your family needs, and He has not forgotten you.",
            verses: [VerseRef("Philippians", 4, 19), VerseRef("Matthew", 6, 31, 33), VerseRef("Hebrews", 13, 5)],
            prayer: "Father, I'm worried about money. You know what we need. Provide for my family, give me wisdom, and give me peace. Amen.",
            smallThing: "Write down three things God has already provided this month.",
            journeyID: "worry_moms", nextRead: VerseRef("Psalms", 37, 25), nextReadLabel: "Not forsaken",
            related: ["anxious", "future", "stress"]),

        GuidanceTopic(
            id: "stress", title: "Stressed and busy", subtitle: "When there's no time to breathe",
            keywords: ["stress", "stressed", "busy", "no time", "hectic", "rushing", "never stop", "juggling", "work", "deadline"],
            word: "You don't have to earn rest. Even one still minute with God can change how the whole day feels.",
            verses: [VerseRef("Psalms", 46, 10), VerseRef("Luke", 10, 41, 42), VerseRef("Exodus", 14, 14)],
            prayer: "Lord, everything feels urgent. Help me be still and know that You are God. Fight for me today. Amen.",
            smallThing: "Set a 1-minute timer and sit in silence with God.",
            journeyID: "peace_moms", nextRead: VerseRef("Isaiah", 26, 3), nextReadLabel: "Perfect peace",
            related: ["overwhelmed", "exhausted", "burnout"]),

        GuidanceTopic(
            id: "comparison", title: "Comparing myself", subtitle: "When other moms seem to do it better",
            keywords: ["compare", "comparing", "comparison", "other moms", "instagram", "social media", "jealous", "envy", "everyone else"],
            word: "You're comparing your behind-the-scenes to someone else's highlight reel. God made you for your family, not theirs.",
            verses: [VerseRef("Galatians", 6, 4), VerseRef("Psalms", 139, 14), VerseRef("Ephesians", 2, 10)],
            prayer: "Lord, help me stop comparing. Thank You for making me just as I am. Help me love my family my way. Amen.",
            smallThing: "Take a one-day break from social media.",
            journeyID: "assurance_moms", nextRead: VerseRef("Proverbs", 31, 30), nextReadLabel: "A woman that feareth the LORD",
            related: ["notenough", "guilt"]),

        GuidanceTopic(
            id: "sick", title: "Sickness and health", subtitle: "When someone you love is unwell",
            keywords: ["sick", "ill", "illness", "hospital", "doctor", "diagnosis", "health", "fever", "surgery", "pain", "cancer"],
            word: "Watching someone you love suffer is so hard. You can bring every fear to God. He is near, and He cares.",
            verses: [VerseRef("Psalms", 46, 1), VerseRef("Jeremiah", 17, 14), VerseRef("Psalms", 121, 7, 8)],
            prayer: "Father, please bring healing. Give the doctors wisdom and give me peace while I wait. Hold us close. Amen.",
            smallThing: "Ask a friend or your church to pray with you.",
            journeyID: "protection_moms", nextRead: VerseRef("Isaiah", 26, 3), nextReadLabel: "Perfect peace",
            related: ["fear", "anxious", "hope"]),

        GuidanceTopic(
            id: "future", title: "Worried about the future", subtitle: "When you can't see what's ahead",
            keywords: ["future", "uncertain", "unknown", "don't know what to do", "what's next", "change", "moving", "decision"],
            word: "You don't have to see the whole road. God gives light for the next step, and He is already there.",
            verses: [VerseRef("Proverbs", 3, 5, 6), VerseRef("Jeremiah", 29, 11), VerseRef("Matthew", 6, 34)],
            prayer: "Lord, I don't know what's ahead. I trust You with it. Direct my path and give me peace for today. Amen.",
            smallThing: "Write down one worry and hand it to God in prayer.",
            journeyID: "future_moms", nextRead: VerseRef("Psalms", 32, 8), nextReadLabel: "I will guide thee",
            related: ["anxious", "wisdom", "fear"]),

        GuidanceTopic(
            id: "hope", title: "Needing hope", subtitle: "When it's hard to keep going",
            keywords: ["hope", "give up", "giving up", "pointless", "nothing changes", "stuck", "discouraged"],
            word: "When you can't find hope, it's okay to borrow some. God's hope doesn't depend on how you feel today.",
            verses: [VerseRef("Romans", 15, 13), VerseRef("Lamentations", 3, 24, 25), VerseRef("Isaiah", 40, 31)],
            prayer: "God of hope, fill me with joy and peace. I feel stuck, but I believe You are working. Help me keep going. Amen.",
            smallThing: "Write down one prayer God has already answered.",
            journeyID: "hope_moms", nextRead: VerseRef("Hebrews", 6, 19), nextReadLabel: "An anchor of the soul",
            related: ["sad", "fargod", "courage"]),

        GuidanceTopic(
            id: "wisdom", title: "Needing wisdom", subtitle: "When you don't know what to do",
            keywords: ["wisdom", "advice", "what should i do", "confused", "guidance", "choose", "choice", "right thing"],
            word: "You don't have to figure it out alone. God loves to give wisdom to anyone who asks, and He won't make you feel silly for asking.",
            verses: [VerseRef("James", 1, 5), VerseRef("Proverbs", 3, 5, 6), VerseRef("Psalms", 32, 8)],
            prayer: "Lord, I need wisdom. Show me what to do and give me peace about it. Help me hear Your voice. Amen.",
            smallThing: "Ask one wise person you trust for their thoughts.",
            journeyID: "wisdom_moms", nextRead: VerseRef("Isaiah", 30, 21), nextReadLabel: "This is the way",
            related: ["future", "child", "marriage"]),

        GuidanceTopic(
            id: "courage", title: "Needing strength", subtitle: "For a hard day ahead",
            keywords: ["strength", "strong", "courage", "brave", "hard day", "big day", "interview", "appointment", "weak"],
            word: "You don't have to feel brave to be brave. God goes before you today, and He will give you what you need.",
            verses: [VerseRef("Joshua", 1, 9), VerseRef("Philippians", 4, 13), VerseRef("Isaiah", 40, 29)],
            prayer: "Lord, give me strength for today. Go before me. Help me be strong and of good courage because You are with me. Amen.",
            smallThing: "Say Joshua 1:9 out loud before the hard moment.",
            journeyID: "courage_moms", nextRead: VerseRef("Psalms", 27, 14), nextReadLabel: "Be of good courage",
            related: ["fear", "hope", "anxious"]),

        GuidanceTopic(
            id: "waiting", title: "Waiting on God", subtitle: "When the answer isn't coming",
            keywords: ["waiting", "wait", "how long", "unanswered", "no answer", "god is silent", "slow"],
            word: "Waiting isn't wasted. God is working even when you can't see it. He is never late.",
            verses: [VerseRef("Psalms", 27, 14), VerseRef("Isaiah", 40, 31), VerseRef("Lamentations", 3, 25, 26)],
            prayer: "Father, this wait is long. Strengthen my heart while I wait on You. Help me trust Your timing. Amen.",
            smallThing: "Write down what you're waiting for and date it. Watch what God does.",
            journeyID: "waiting_moms", nextRead: VerseRef("Habakkuk", 2, 3), nextReadLabel: "It will surely come",
            related: ["hope", "infertility", "future"]),

        GuidanceTopic(
            id: "prayer", title: "Don't know how to pray", subtitle: "When words won't come",
            keywords: ["pray", "prayer", "how to pray", "don't know what to say", "no words", "can't pray"],
            word: "You don't need fancy words. Even a sigh is a prayer. The Holy Spirit helps you pray when you can't.",
            verses: [VerseRef("Romans", 8, 26), VerseRef("Psalms", 62, 8), VerseRef("Jeremiah", 33, 3)],
            prayer: "God, I don't know what to say, so I'll just say this: I need You. Hear my heart. Amen.",
            smallThing: "Tell God three things: thank You, sorry, and please.",
            journeyID: "prayer_moms", nextRead: VerseRef("Matthew", 6, 6), nextReadLabel: "Pray in secret",
            related: ["fargod", "general"]),

        GuidanceTopic(
            id: "grateful", title: "Grateful and happy", subtitle: "When you want to thank God",
            keywords: ["grateful", "thankful", "thank you", "happy", "blessed", "joy", "good day", "answered prayer", "praise"],
            word: "Thank you for bringing your joy here too. God loves to celebrate with you.",
            verses: [VerseRef("Psalms", 107, 1), VerseRef("Psalms", 118, 24), VerseRef("1 Thessalonians", 5, 16, 18)],
            prayer: "Thank You, Lord, for this good gift. Help me notice Your goodness all day long. Amen.",
            smallThing: "Tell someone what you're thankful for today.",
            journeyID: "joy_moms", nextRead: VerseRef("Psalms", 16, 11), nextReadLabel: "Fulness of joy",
            related: ["hope", "prayer"])
    ]
}
