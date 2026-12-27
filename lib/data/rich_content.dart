// Rich education library for Menopause & Perimenopause Log.
//
// Education and tracking only. Nothing here diagnoses, treats, or doses.
// Treatment choices, including HRT, are general information to discuss
// with a clinician who knows the woman's own history.
//
// Sources named in the content: NICE NG23 (Menopause: diagnosis and
// management) and NHS condition pages (menopause, HRT, osteoporosis and
// related conditions). Simple short sentences, English and Arabic,
// feminine Arabic address, Latin digits only.

/// Disclaimer shown with the library, English.
const String richDisclaimerEn =
    "Education and tracking only. This library does not diagnose or treat. "
    "For diagnosis or treatment, talk to a doctor who knows your history.";

/// Disclaimer shown with the library, Arabic.
const String richDisclaimerAr =
    "للتثقيف والتسجيل فقط. هذه المكتبة لا تشخّص ولا تعالج. "
    "للتشخيص أو العلاج تحدثي مع طبيب يعرف تاريخك الصحي.";

// ---------------------------------------------------------------------------
// Named sources (label + URL), reused by topics and FAQs.
// ---------------------------------------------------------------------------

const String srcNiceLabel = "NICE NG23: Menopause";
const String srcNiceUrl = "https://www.nice.org.uk/guidance/ng23";
const String srcNhsMenopauseLabel = "NHS: Menopause";
const String srcNhsMenopauseUrl = "https://www.nhs.uk/conditions/menopause/";
const String srcNhsHrtLabel = "NHS: Hormone replacement therapy (HRT)";
const String srcNhsHrtUrl =
    "https://www.nhs.uk/conditions/hormone-replacement-therapy-hrt/";
const String srcNhsOsteoporosisLabel = "NHS: Osteoporosis";
const String srcNhsOsteoporosisUrl =
    "https://www.nhs.uk/conditions/osteoporosis/";
const String srcNhsInsomniaLabel = "NHS: Insomnia";
const String srcNhsInsomniaUrl = "https://www.nhs.uk/conditions/insomnia/";
const String srcNhsAnxietyLabel = "NHS: Generalised anxiety disorder";
const String srcNhsAnxietyUrl =
    "https://www.nhs.uk/mental-health/conditions/generalised-anxiety-disorder/";
const String srcNhsDepressionLabel = "NHS: Depression in adults";
const String srcNhsDepressionUrl =
    "https://www.nhs.uk/mental-health/conditions/depression-in-adults/";
const String srcNhsHeavyPeriodsLabel = "NHS: Heavy periods";
const String srcNhsHeavyPeriodsUrl =
    "https://www.nhs.uk/conditions/heavy-periods/";
const String srcNhsIrregularPeriodsLabel = "NHS: Irregular periods";
const String srcNhsIrregularPeriodsUrl =
    "https://www.nhs.uk/conditions/irregular-periods/";
const String srcNhsBloodPressureLabel = "NHS: High blood pressure";
const String srcNhsBloodPressureUrl =
    "https://www.nhs.uk/conditions/high-blood-pressure-hypertension/";
const String srcNhsHeartLabel = "NHS: Coronary heart disease";
const String srcNhsHeartUrl =
    "https://www.nhs.uk/conditions/coronary-heart-disease/";
const String srcNhsDiabetesLabel = "NHS: Type 2 diabetes";
const String srcNhsDiabetesUrl =
    "https://www.nhs.uk/conditions/type-2-diabetes/";
const String srcNhsBladderLabel = "NHS: Urinary incontinence";
const String srcNhsBladderUrl =
    "https://www.nhs.uk/conditions/urinary-incontinence/";
const String srcNhsJointsLabel = "NHS: Osteoarthritis";
const String srcNhsJointsUrl = "https://www.nhs.uk/conditions/osteoarthritis/";

// ---------------------------------------------------------------------------
// Models
// ---------------------------------------------------------------------------

/// One coloured block inside a topic. One idea per block.
/// [kind] is one of: what, helps, track, doctor.
class RichBlock {
  final String kind;
  final String titleEn;
  final String titleAr;
  final String bodyEn;
  final String bodyAr;

  const RichBlock({
    required this.kind,
    required this.titleEn,
    required this.titleAr,
    required this.bodyEn,
    required this.bodyAr,
  });

  /// Block colour by kind, so every topic reads the same way.
  int get colorValue {
    switch (kind) {
      case "helps":
        return 0xFF2E7D5B; // green: what helps day to day
      case "track":
        return 0xFF31597F; // blue: track this
      case "doctor":
        return 0xFFA63D40; // red: see a doctor if
      case "what":
      default:
        return 0xFF8A5A44; // warm brown: what it is
    }
  }

  bool get isDoctorBlock => kind == "doctor";
}

/// One topic: a short summary plus exactly 4 blocks
/// (what it is / what helps day to day / track this / see a doctor if).
class RichTopic {
  final String id;
  final String titleEn;
  final String titleAr;
  final String summaryEn;
  final String summaryAr;
  final int minutes;
  final bool isFree;
  final String sourceLabel;
  final String sourceUrl;
  final List<RichBlock> blocks;

  const RichTopic({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.summaryEn,
    required this.summaryAr,
    required this.minutes,
    required this.isFree,
    required this.sourceLabel,
    required this.sourceUrl,
    required this.blocks,
  });
}

/// One library category with its topics.
class RichCategory {
  final String id;
  final String titleEn;
  final String titleAr;
  final String subtitleEn;
  final String subtitleAr;
  final int colorValue;
  final String iconName;
  final List<RichTopic> topics;

  const RichCategory({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.subtitleEn,
    required this.subtitleAr,
    required this.colorValue,
    required this.iconName,
    required this.topics,
  });

  int get topicCount => topics.length;
  int get freeTopicCount => topics.where((t) => t.isFree).length;
  int get proTopicCount => topics.where((t) => !t.isFree).length;
}

/// A question worth asking at an appointment, and why it helps to ask it.
class DoctorQuestion {
  final String id;
  final String groupEn;
  final String groupAr;
  final String questionEn;
  final String questionAr;
  final String whyEn;
  final String whyAr;
  final bool isFree;

  const DoctorQuestion({
    required this.id,
    required this.groupEn,
    required this.groupAr,
    required this.questionEn,
    required this.questionAr,
    required this.whyEn,
    required this.whyAr,
    required this.isFree,
  });
}

/// A common question or myth, answered in plain words.
class Faq {
  final String id;
  final String questionEn;
  final String questionAr;
  final String answerEn;
  final String answerAr;
  final bool isMyth;
  final String sourceLabel;
  final String sourceUrl;
  final bool isFree;

  const Faq({
    required this.id,
    required this.questionEn,
    required this.questionAr,
    required this.answerEn,
    required this.answerAr,
    required this.isMyth,
    required this.sourceLabel,
    required this.sourceUrl,
    required this.isFree,
  });
}

/// A step-by-step checklist. [stepsEn] and [stepsAr] have the same length.
class Checklist {
  final String id;
  final String titleEn;
  final String titleAr;
  final String introEn;
  final String introAr;
  final List<String> stepsEn;
  final List<String> stepsAr;
  final int colorValue;
  final String iconName;
  final bool isFree;

  const Checklist({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.introEn,
    required this.introAr,
    required this.stepsEn,
    required this.stepsAr,
    required this.colorValue,
    required this.iconName,
    required this.isFree,
  });

  int get stepCount => stepsEn.length;
}

/// One small daily habit card.
class HabitCard {
  final String id;
  final String titleEn;
  final String titleAr;
  final String bodyEn;
  final String bodyAr;
  final String whenEn;
  final String whenAr;
  final int minutes;
  final int colorValue;
  final String iconName;
  final bool isFree;

  const HabitCard({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.bodyEn,
    required this.bodyAr,
    required this.whenEn,
    required this.whenAr,
    required this.minutes,
    required this.colorValue,
    required this.iconName,
    required this.isFree,
  });
}

// ---------------------------------------------------------------------------
// Library: 16 categories, 6 topics each.
// ---------------------------------------------------------------------------

const List<RichCategory> richCategories = [
  RichCategory(
    id: "hot_flashes",
    titleEn: "Hot flashes",
    titleAr: "الهبات الساخنة",
    subtitleEn: "Sudden heat, flushing and sweating in the day",
    subtitleAr: "حرارة مفاجئة واحمرار وتعرق في النهار",
    colorValue: 0xFFC2542B,
    iconName: "whatshot",
    topics: [
      RichTopic(
        id: "hf_what",
        titleEn: "What a hot flash really is",
        titleAr: "ما الهبة الساخنة فعلاً",
        summaryEn: "A short wave of heat from the chest and face.",
        summaryAr: "موجة حرارة قصيرة من الصدر والوجه.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما هي", bodyEn: "A hot flash is a sudden feeling of heat, often in the face, neck and chest. The skin may flush and sweat, then feel cold as it passes. Most flashes last a few minutes.", bodyAr: "الهبة الساخنة شعور مفاجئ بالحرارة، غالباً في الوجه والرقبة والصدر. قد يحمر الجلد ويتعرق، ثم تشعرين بالبرد بعدها. تدوم معظم الهبات دقائق قليلة."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Cool the skin fast: a fan, cold water on the wrists, or stepping outside. Slow breathing during the wave can make it feel shorter and less frightening.", bodyAr: "برّدي الجلد بسرعة: مروحة، أو ماء بارد على المعصمين، أو الخروج للهواء. التنفس البطيء أثناء الموجة قد يجعلها تبدو أقصر وأقل إخافة."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Count flashes each day and note the time. Mark strong ones that stop what you are doing. A week of counts shows more than memory does.", bodyAr: "عدّي الهبات كل يوم وسجّلي وقتها. علّمي القوية التي توقف ما تفعلينه. أسبوع من العدّ يوضح أكثر من الذاكرة."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Flashes come with palpitations that do not settle, chest pain, or fainting. Also ask if flashes start well before age 45, so other causes can be checked.", bodyAr: "جاءت الهبات مع خفقان لا يهدأ، أو ألم في الصدر، أو إغماء. واسألي أيضاً إن بدأت الهبات قبل سن 45 بوقت طويل، حتى تُفحص أسباب أخرى."),
        ],
      ),
      RichTopic(
        id: "hf_triggers",
        titleEn: "Find your own triggers",
        titleAr: "اعرفي محفزاتك أنتِ",
        summaryEn: "Heat, stress, spicy food and alcohol stir some women.",
        summaryAr: "الحرارة والتوتر والطعام الحار والكحول تحفز بعض النساء.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "Triggers differ", titleAr: "المحفزات تختلف", bodyEn: "Common triggers are hot rooms, hot drinks, spicy food, alcohol, stress and tight clothes. Your list may be shorter, or different. Only your own record can tell.", bodyAr: "المحفزات الشائعة هي الغرف الحارة والمشروبات الساخنة والطعام الحار والكحول والتوتر والملابس الضيقة. قائمتك قد تكون أقصر أو مختلفة. سجلك وحده يخبرك."),
          RichBlock(kind: "helps", titleEn: "Test one change", titleAr: "جرّبي تغييراً واحداً", bodyEn: "Change one thing for a week, such as cooler drinks in the evening. If flashes drop, keep the change. Testing everything at once teaches nothing.", bodyAr: "غيّري شيئاً واحداً لأسبوع، مثل مشروبات أبرد في المساء. إن قلّت الهبات، ثبّتي التغيير. تجربة كل شيء معاً لا تعلّم شيئاً."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "For each strong flash, write what happened in the hour before it. After 2 weeks, circle the pattern that repeats. Bring that page to your appointment.", bodyAr: "لكل هبة قوية، اكتبي ما حدث في الساعة قبلها. بعد أسبوعين، حددي النمط المتكرر. خذي تلك الصفحة إلى موعدك."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Flashes are frequent and no trigger explains them, or they ruin work and sleep. Guidance lists treatment options to discuss; you do not have to simply endure them.", bodyAr: "كانت الهبات متكررة ولا محفز يفسرها، أو أفسدت العمل والنوم. تذكر الإرشادات خيارات علاج للنقاش؛ لست مضطرة لتحملها فقط."),
        ],
      ),
      RichTopic(
        id: "hf_cooling",
        titleEn: "Cooling your home and desk",
        titleAr: "تبريد البيت والمكتب",
        summaryEn: "Small setup changes cut the worst moments.",
        summaryAr: "تغييرات صغيرة في المكان تخفف أصعب اللحظات.",
        minutes: 2,
        isFree: true,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "Why setup matters", titleAr: "لماذا يهم المكان", bodyEn: "A flash feels worse in a warm, still room. Moving air helps sweat cool the skin. The goal is not a cold house, just a quick way to cool down.", bodyAr: "تبدو الهبة أسوأ في غرفة دافئة بلا هواء. الهواء المتحرك يساعد العرق على تبريد الجلد. الهدف ليس بيتاً بارداً، بل طريقة سريعة للتبريد."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Keep a small fan where you sit most, and cold water within reach. Open a window before cooking or ironing. Sit near a door or window in long meetings.", bodyAr: "ضعي مروحة صغيرة حيث تجلسين غالباً، وماء بارداً قريباً منك. افتحي نافذة قبل الطبخ أو الكي. اجلسي قرب باب أو نافذة في الاجتماعات الطويلة."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note where your worst flashes happen: kitchen, office, car, bed. Fix the worst place first. One fixed place can remove many bad moments.", bodyAr: "سجّلي أين تحدث أسوأ هباتك: المطبخ، المكتب، السيارة، السرير. أصلحي أسوأ مكان أولاً. مكان واحد مُصلح قد يزيل لحظات صعبة كثيرة."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Cooling tricks are no longer enough and flashes still control your day. That is a medical conversation, not a failure of effort on your part.", bodyAr: "لم تعد حيل التبريد تكفي وما زالت الهبات تتحكم بيومك. هذا حديث طبي، وليس فشلاً في جهدك."),
        ],
      ),
      RichTopic(
        id: "hf_clothes",
        titleEn: "Layers you can remove fast",
        titleAr: "طبقات تنزعينها بسرعة",
        summaryEn: "Breathable layers beat one warm outfit.",
        summaryAr: "طبقات خفيفة تتنفس أفضل من لباس دافئ واحد.",
        minutes: 2,
        isFree: false,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "During a flash the body needs to lose heat fast. Trapped heat under tight or synthetic clothes makes the wave longer. Layers let you adjust in seconds.", bodyAr: "أثناء الهبة يحتاج الجسم لفقد الحرارة بسرعة. الحرارة المحبوسة تحت ملابس ضيقة أو صناعية تطيل الموجة. الطبقات تتيح التعديل في ثوانٍ."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Choose cotton, linen or other breathable fabrics next to the skin. Wear a cardigan or jacket you can take off without fuss. Keep a spare top at work.", bodyAr: "اختاري القطن أو الكتان أو أقمشة تتنفس قرب الجلد. ارتدي سترة تنزعينها بسهولة. اتركي بلوزة احتياطية في العمل."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Mark days when clothes made a flash worse. Note the fabric, not just the outfit. Patterns in fabric are easy to fix when shopping.", bodyAr: "علّمي الأيام التي زادت فيها الملابس الهبة سوءاً. سجّلي القماش، لا اللباس فقط. أنماط القماش سهلة الإصلاح عند الشراء."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Sweating soaks through clothes many times a day, or comes with weight loss you cannot explain. Those signs deserve a check for other causes.", bodyAr: "بلّل العرق ملابسك مرات كثيرة في اليوم، أو جاء مع فقد وزن لا تفسرينه. هذه العلامات تستحق فحص أسباب أخرى."),
        ],
      ),
      RichTopic(
        id: "hf_work",
        titleEn: "Flashes at work and in public",
        titleAr: "الهبات في العمل وأمام الناس",
        summaryEn: "A plan removes most of the embarrassment.",
        summaryAr: "خطة بسيطة تزيل معظم الإحراج.",
        minutes: 3,
        isFree: false,
        sourceLabel: srcNiceLabel,
        sourceUrl: srcNiceUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما المشكلة", bodyEn: "Many women fear the flash less than being seen having one. Worry itself can trigger the next flash. A small plan breaks that circle.", bodyAr: "كثير من النساء يخفن من أن يراهنّ أحد أثناء الهبة أكثر من الهبة نفسها. والقلق نفسه قد يحفز الهبة التالية. خطة صغيرة تكسر هذه الدائرة."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Keep water, a fan and tissues in your bag. Choose the seat near air or a door. A short calm sentence, such as asking for a minute, is enough; long apologies are not needed.", bodyAr: "احتفظي بماء ومروحة ومناديل في حقيبتك. اختاري المقعد قرب الهواء أو الباب. جملة قصيرة هادئة، كطلب دقيقة، تكفي؛ لا حاجة لاعتذار طويل."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Write how often flashes interrupt work tasks each week. Note meetings missed or left early. This record supports asking for simple adjustments at work.", bodyAr: "اكتبي كم مرة تقاطع الهبات مهام عملك كل أسبوع. سجّلي الاجتماعات التي فاتتك أو غادرتها مبكراً. هذا السجل يدعم طلب تعديلات بسيطة في العمل."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "You start avoiding work, travel or people because of flashes. Avoidance shrinks life quietly. A doctor can discuss options that reduce flashes themselves.", bodyAr: "بدأت تتجنبين العمل أو السفر أو الناس بسبب الهبات. التجنب يضيّق الحياة بهدوء. يستطيع الطبيب مناقشة خيارات تخفف الهبات نفسها."),
        ],
      ),
      RichTopic(
        id: "hf_not_menopause",
        titleEn: "When heat is not menopause",
        titleAr: "عندما لا تكون الحرارة من سن اليأس",
        summaryEn: "Other conditions can look the same.",
        summaryAr: "حالات أخرى قد تبدو مشابهة.",
        minutes: 3,
        isFree: false,
        sourceLabel: srcNiceLabel,
        sourceUrl: srcNiceUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "An overactive thyroid, some medicines, infections and anxiety can all cause heat and sweating. Menopause is common at this age, but it is not the only cause.", bodyAr: "فرط نشاط الغدة الدرقية وبعض الأدوية والالتهابات والقلق كلها قد تسبب حرارة وتعرقاً. سن اليأس شائع في هذا العمر، لكنه ليس السبب الوحيد."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "List every medicine you take, including ones bought without prescription. Note when the heat started next to any new medicine. That timeline helps a clinician sort causes.", bodyAr: "اكتبي كل دواء تأخذينه، بما فيه ما يُشترى دون وصفة. سجّلي متى بدأت الحرارة بجانب أي دواء جديد. هذا الخط الزمني يساعد الطبيب على فرز الأسباب."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Track weight, heartbeat feelings, tremor, fever and bowel changes beside the flashes. Extra signs point away from simple menopause flashes.", bodyAr: "سجّلي الوزن وشعور ضربات القلب والرعشة والحمى وتغير الإخراج بجانب الهبات. العلامات الإضافية تشير بعيداً عن هبات سن اليأس البسيطة."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Heat comes with fever, fast heartbeat at rest, shaking hands, or losing weight without trying. Ask for a check rather than assuming menopause.", bodyAr: "جاءت الحرارة مع حمى، أو ضربات سريعة وقت الراحة، أو رعشة يدين، أو فقد وزن دون محاولة. اطلبي فحصاً بدل افتراض سن اليأس."),
        ],
      ),
    ],
  ),
  RichCategory(
    id: "night_sweats",
    titleEn: "Night sweats",
    titleAr: "التعرق الليلي",
    subtitleEn: "Waking hot, wet and wide awake",
    subtitleAr: "استيقاظ بحرارة وعرق ويقظة تامة",
    colorValue: 0xFF3D4E8A,
    iconName: "nights_stay",
    topics: [
      RichTopic(
        id: "ns_what",
        titleEn: "Why nights feel worse",
        titleAr: "لماذا تبدو الليالي أسوأ",
        summaryEn: "A flash at night also steals sleep.",
        summaryAr: "الهبة في الليل تسرق النوم أيضاً.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما هو", bodyEn: "Night sweats are hot flashes during sleep. You may wake hot and wet, then feel cold. The broken sleep often matters more than the sweat itself.", bodyAr: "التعرق الليلي هبات ساخنة أثناء النوم. قد تستيقظين حارة ومبللة، ثم تشعرين بالبرد. النوم المتقطع غالباً أهم من العرق نفسه."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Cool the bedroom before bed, not after you wake. A fan running all night helps many women more than a fan switched on in panic.", bodyAr: "برّدي غرفة النوم قبل النوم، لا بعد الاستيقاظ. مروحة تعمل طوال الليل تساعد كثيرات أكثر من مروحة تُشغّل بذعر."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Count wake-ups each night and note the time of the first one. Mark nights you change clothes or sheets. Bring 2 weeks of counts to your visit.", bodyAr: "عدّي مرات الاستيقاظ كل ليلة وسجّلي وقت أول مرة. علّمي الليالي التي تغيرين فيها الملابس أو الشراشف. خذي عدّ أسبوعين إلى موعدك."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Sweats soak the bed most nights, or come with fever, cough or weight loss. Those need a check for causes beyond menopause.", bodyAr: "بلّل العرق السرير معظم الليالي، أو جاء مع حمى أو سعال أو فقد وزن. هذه تحتاج فحص أسباب غير سن اليأس."),
        ],
      ),
      RichTopic(
        id: "ns_bedroom",
        titleEn: "Set up a cooler bedroom",
        titleAr: "جهّزي غرفة نوم أبرد",
        summaryEn: "Air, layers and a spare set by the bed.",
        summaryAr: "هواء وطبقات وطقم احتياطي قرب السرير.",
        minutes: 2,
        isFree: true,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "A slightly cool room helps the body stay asleep. Heavy covers trap heat and turn a small flash into a soaking sweat. Light layers you can push off work better.", bodyAr: "غرفة باردة قليلاً تساعد الجسم على البقاء نائماً. الأغطية الثقيلة تحبس الحرارة وتحول هبة صغيرة إلى عرق غزير. طبقات خفيفة تدفعينها عنك أفضل."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Use 2 light blankets instead of 1 heavy one. Keep a spare nightdress and small towel by the bed. Changing fast, in dim light, helps you fall back asleep.", bodyAr: "استخدمي بطانيتين خفيفتين بدل واحدة ثقيلة. ضعي ثوب نوم احتياطياً ومنشفة صغيرة قرب السرير. التغيير السريع في ضوء خافت يساعدك على العودة للنوم."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note room setup beside each night score for 1 week. You may find one setup clearly wins. Keep that setup as your default.", bodyAr: "سجّلي تجهيز الغرفة بجانب درجة كل ليلة لأسبوع. قد تجدين تجهيزاً يفوز بوضوح. اجعليه وضعك الدائم."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "You still wake many times nightly after fixing the room. Treating the flashes themselves is then the honest next topic with a clinician.", bodyAr: "ما زلت تستيقظين مرات كثيرة ليلاً بعد إصلاح الغرفة. علاج الهبات نفسها هو الموضوع التالي الصادق مع الطبيب."),
        ],
      ),
      RichTopic(
        id: "ns_bedding",
        titleEn: "Bedding and night clothes",
        titleAr: "الفراش وملابس النوم",
        summaryEn: "Breathable fabric, dry faster, sleep sooner.",
        summaryAr: "قماش يتنفس، جفاف أسرع، نوم أقرب.",
        minutes: 2,
        isFree: false,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Synthetic bedding holds sweat against the skin. Cotton and linen breathe and dry faster. The chill after a sweat is often what keeps women awake.", bodyAr: "الفراش الصناعي يحبس العرق على الجلد. القطن والكتان يتنفسان ويجفان أسرع. البرد بعد العرق غالباً ما يُبقي المرأة مستيقظة."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Choose loose cotton night clothes. Keep a dry layer to pull on after a sweat. A towel on the pillow can save changing the whole bed at 3 in the morning.", bodyAr: "اختاري ملابس نوم قطنية واسعة. احتفظي بطبقة جافة تلبسينها بعد العرق. منشفة على الوسادة قد تغنيك عن تغيير السرير كله في الثالثة فجراً."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Mark nights you had to change clothes. Fewer changes is a clear sign of progress, even before sweats fully stop.", bodyAr: "علّمي الليالي التي اضطررت فيها لتغيير الملابس. قلة التغيير علامة تقدم واضحة، حتى قبل توقف العرق تماماً."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Skin becomes sore, itchy or infected from constant dampness. Also ask if sweats are new and strong while periods are still regular and you are under 45.", bodyAr: "أصبح الجلد مؤلماً أو حاكاً أو ملتهباً من الرطوبة الدائمة. واسألي أيضاً إن كان العرق جديداً وقوياً ودورتك منتظمة وعمرك تحت 45."),
        ],
      ),
      RichTopic(
        id: "ns_3am",
        titleEn: "The 3 in the morning wake-up",
        titleAr: "الاستيقاظ في الثالثة فجراً",
        summaryEn: "What to do in the first 10 minutes.",
        summaryAr: "ماذا تفعلين في أول 10 دقائق.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsInsomniaLabel,
        sourceUrl: srcNhsInsomniaUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Many women wake at the same early hour, hot or anxious, with a busy mind. Checking the clock and counting lost sleep makes returning to sleep harder.", bodyAr: "كثيرات يستيقظن في الساعة المبكرة نفسها، بحرارة أو قلق وذهن مشغول. النظر للساعة وعدّ النوم الضائع يجعل العودة للنوم أصعب."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Cool down, sip water, and keep lights dim. If you are still wide awake after about 20 minutes, get up to a quiet dim room until sleepy. Avoid phone scrolling in bed.", bodyAr: "برّدي جسمك، اشربي ماء، وأبقي الضوء خافتاً. إن بقيت مستيقظة تماماً بعد نحو 20 دقيقة، قومي لغرفة هادئة خافتة حتى تنعسي. تجنبي تصفح الهاتف في السرير."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note wake time, whether you were hot, and when you slept again. A fixed wake time with heat points to sweats; racing thoughts point to anxiety or stress.", bodyAr: "سجّلي وقت الاستيقاظ، وهل كنت حارة، ومتى نمت مجدداً. وقت ثابت مع حرارة يشير للعرق؛ وأفكار متسارعة تشير للقلق أو التوتر."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Early waking comes with low mood most days, loss of interest, or hopeless thoughts. That pattern needs prompt medical help, not only sleep tips.", bodyAr: "جاء الاستيقاظ المبكر مع مزاج منخفض معظم الأيام، أو فقد اهتمام، أو أفكار يائسة. هذا النمط يحتاج مساعدة طبية سريعة، لا نصائح نوم فقط."),
        ],
      ),
      RichTopic(
        id: "ns_partner",
        titleEn: "Sharing a bed and a room",
        titleAr: "مشاركة السرير والغرفة",
        summaryEn: "Two blankets solve many arguments.",
        summaryAr: "بطانيتان تحلان خلافات كثيرة.",
        minutes: 2,
        isFree: false,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما المشكلة", bodyEn: "Partners often sleep at different temperatures. One heavy shared blanket forces a compromise nobody wins. Restlessness at night can strain both people.", bodyAr: "الشريكان غالباً ينامان بحرارتين مختلفتين. بطانية ثقيلة مشتركة تفرض حلاً لا يرضي أحداً. التقلب ليلاً قد يرهق الطرفين."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Use separate blankets, and a fan aimed at your side. Explain the plan once, calmly, in the daytime. A partner who understands the plan sleeps better too.", bodyAr: "استخدمي بطانيتين منفصلتين، ومروحة موجهة لجهتك. اشرحي الخطة مرة واحدة بهدوء في النهار. الشريك الذي يفهم الخطة ينام أفضل أيضاً."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note nights your sleep disturbed your partner, and nights theirs disturbed you. Snoring with pauses in breathing is worth its own note.", bodyAr: "سجّلي الليالي التي أزعج فيها نومك شريكك، وليالي أزعجك نومه. الشخير مع توقف التنفس يستحق ملاحظة خاصة."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Either of you snores loudly with breathing pauses, or wakes gasping. Sleep apnoea is treatable and often missed in women.", bodyAr: "شخر أحدكما بصوت عالٍ مع توقف تنفس، أو استيقظ لاهثاً. انقطاع التنفس أثناء النوم قابل للعلاج وكثيراً ما يُفوّت عند النساء."),
        ],
      ),
      RichTopic(
        id: "ns_red_flags",
        titleEn: "Night sweats that need checking",
        titleAr: "تعرق ليلي يحتاج فحصاً",
        summaryEn: "Fever, weight loss and lumps change the story.",
        summaryAr: "الحمى وفقد الوزن والكتل تغير القصة.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNiceLabel,
        sourceUrl: srcNiceUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Menopause sweats are common, but drenching sweats with other signs can come from infection, thyroid problems or other illness. The company a symptom keeps matters.", bodyAr: "عرق سن اليأس شائع، لكن العرق الغزير مع علامات أخرى قد يأتي من التهاب أو مشاكل غدة أو مرض آخر. ما يرافق العرض يهم."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Take your temperature on a bad night and write it down. Note appetite, cough, pain and any lump you notice. Facts help a clinician decide what to check first.", bodyAr: "قيسي حرارتك في ليلة صعبة واكتبيها. سجّلي الشهية والسعال والألم وأي كتلة تلاحظينها. الحقائق تساعد الطبيب على قرار ما يُفحص أولاً."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Weigh yourself weekly at the same time for a month. Losing weight without trying, beside sweats, is important information.", bodyAr: "زني نفسك أسبوعياً في الوقت نفسه لشهر. فقد الوزن دون محاولة، بجانب العرق، معلومة مهمة."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Sweats come with fever, unexplained weight loss, a new lump, night pain, or a cough lasting weeks. Ask soon; do not wait for a routine review.", bodyAr: "جاء العرق مع حمى، أو فقد وزن غير مفسر، أو كتلة جديدة، أو ألم ليلي، أو سعال يدوم أسابيع. اسألي قريباً؛ لا تنتظري مراجعة عادية."),
        ],
      ),
    ],
  ),
  RichCategory(
    id: "sleep",
    titleEn: "Sleep",
    titleAr: "النوم",
    subtitleEn: "Falling asleep, staying asleep, waking rested",
    subtitleAr: "النوم والبقاء نائمة والاستيقاظ مرتاحة",
    colorValue: 0xFF5B4A8A,
    iconName: "bedtime",
    topics: [
      RichTopic(
        id: "sl_changes",
        titleEn: "How sleep changes now",
        titleAr: "كيف يتغير النوم الآن",
        summaryEn: "Lighter sleep is common in these years.",
        summaryAr: "النوم الأخف شائع في هذه السنوات.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsInsomniaLabel,
        sourceUrl: srcNhsInsomniaUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Sleep often becomes lighter and more broken around menopause. Sweats, anxiety, bladder trips and pain all play a part. One bad night is normal; a pattern is worth treating.", bodyAr: "يصبح النوم غالباً أخف وأكثر تقطعاً حول سن اليأس. العرق والقلق وزيارات الحمام والألم كلها تشارك. ليلة سيئة واحدة طبيعية؛ النمط المتكرر يستحق العلاج."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Keep the same wake time every day, even after a bad night. Morning daylight anchors the body clock better than a long lie-in.", bodyAr: "حافظي على وقت استيقاظ واحد كل يوم، حتى بعد ليلة سيئة. ضوء الصباح يثبّت ساعة الجسم أفضل من نوم طويل متأخر."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Rate sleep 1 to 5 each morning and note wake-ups. After 2 weeks you can see whether sweats, pain or worry break your sleep most.", bodyAr: "قيّمي النوم من 1 إلى 5 كل صباح وسجّلي مرات الاستيقاظ. بعد أسبوعين ترين هل العرق أم الألم أم القلق يكسر نومك أكثر."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Poor sleep lasts most nights for weeks and harms daytime life. Ask about sleep treatment options and whether flashes or mood need treating first.", bodyAr: "دام النوم السيئ معظم الليالي لأسابيع وأضر بحياتك نهاراً. اسألي عن خيارات علاج النوم وهل الهبات أو المزاج يحتاجان علاجاً أولاً."),
        ],
      ),
      RichTopic(
        id: "sl_winddown",
        titleEn: "A wind-down that works",
        titleAr: "تهدئة مسائية تنجح",
        summaryEn: "The last hour sets up the night.",
        summaryAr: "الساعة الأخيرة تجهز الليل.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsInsomniaLabel,
        sourceUrl: srcNhsInsomniaUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "The brain needs a signal that the day is ending. Bright light, work messages and news keep it alert. A calm repeated routine becomes that signal.", bodyAr: "يحتاج الدماغ إشارة أن اليوم ينتهي. الضوء القوي ورسائل العمل والأخبار تبقيه منتبهاً. روتين هادئ متكرر يصبح تلك الإشارة."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Dim lights an hour before bed. Shower, stretch gently, read on paper, or listen to calm audio. Write tomorrow worries on a list, then close the list.", bodyAr: "خففي الأضواء قبل النوم بساعة. استحمي، تمددي بلطف، اقرئي ورقاً، أو اسمعي صوتاً هادئاً. اكتبي هموم الغد في قائمة، ثم أغلقي القائمة."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Mark nights you did the full routine. Compare sleep scores after 2 weeks. Keep only the steps that truly help you.", bodyAr: "علّمي الليالي التي أكملت فيها الروتين. قارني درجات النوم بعد أسبوعين. احتفظي فقط بالخطوات التي تساعدك فعلاً."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "You dread bedtime or lie awake worrying most nights. That pattern responds to structured sleep therapy; ask what is available locally.", bodyAr: "صرت تخشين وقت النوم أو ترقدين قلقة معظم الليالي. هذا النمط يستجيب لعلاج نوم منظم؛ اسألي عما يتوفر محلياً."),
        ],
      ),
      RichTopic(
        id: "sl_caffeine",
        titleEn: "Caffeine, alcohol and timing",
        titleAr: "الكافيين والكحول والتوقيت",
        summaryEn: "Both can quietly break the second half of sleep.",
        summaryAr: "كلاهما قد يكسر بهدوء النصف الثاني من النوم.",
        minutes: 3,
        isFree: false,
        sourceLabel: srcNhsInsomniaLabel,
        sourceUrl: srcNhsInsomniaUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Caffeine stays in the body for many hours. Alcohol can help falling asleep, then fragment sleep later and trigger sweats. Timing matters as much as amount.", bodyAr: "يبقى الكافيين في الجسم ساعات كثيرة. الكحول قد يساعد على بدء النوم، ثم يقطّع النوم لاحقاً ويحفز العرق. التوقيت يهم بقدر الكمية."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Try no caffeine after midday for 2 weeks. If you drink alcohol, keep it earlier and smaller, and note the nights you skip it. Let your own data decide.", bodyAr: "جرّبي بلا كافيين بعد الظهر لأسبوعين. إن شربت كحولاً، اجعليه أبكر وأقل، وسجّلي الليالي التي تتركينه فيها. دعي بياناتك تقرر."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Write last caffeine time and any evening alcohol beside sleep score. Patterns often surprise women who felt sure there was no link.", bodyAr: "اكتبي وقت آخر كافيين وأي كحول مسائي بجانب درجة النوم. الأنماط كثيراً ما تفاجئ نساء كنّ واثقات أنه لا رابط."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "You need alcohol to fall asleep, or cutting down feels hard. That is a health topic to raise openly; help exists and judgement does not help.", bodyAr: "احتجت الكحول للنوم، أو صعب عليك تقليله. هذا موضوع صحي يُطرح بصراحة؛ المساعدة موجودة والحكم لا ينفع."),
        ],
      ),
      RichTopic(
        id: "sl_naps",
        titleEn: "Naps without ruining the night",
        titleAr: "قيلولة دون إفساد الليل",
        summaryEn: "Short and early beats long and late.",
        summaryAr: "قصيرة ومبكرة أفضل من طويلة ومتأخرة.",
        minutes: 2,
        isFree: false,
        sourceLabel: srcNhsInsomniaLabel,
        sourceUrl: srcNhsInsomniaUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "A long late nap steals sleep pressure from the night. A short early nap can restore energy without that cost. The difference is timing and length.", bodyAr: "قيلولة طويلة متأخرة تسرق ضغط النوم من الليل. قيلولة قصيرة مبكرة قد تعيد الطاقة دون تلك الكلفة. الفرق هو التوقيت والطول."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "If you nap, set an alarm for 20 to 30 minutes and nap before mid-afternoon. Get daylight and a short walk after waking from a nap.", bodyAr: "إن قلتِ، اضبطي منبهاً على 20 إلى 30 دقيقة وقولي قبل منتصف العصر. خذي ضوء نهار ومشياً قصيراً بعد الاستيقاظ من القيلولة."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note nap length and that night sleep score. Some women nap well; others pay at night. Your record settles the question.", bodyAr: "سجّلي طول القيلولة ودرجة نوم تلك الليلة. بعض النساء تنفعهن القيلولة؛ وأخريات يدفعن الثمن ليلاً. سجلك يحسم السؤال."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "You fall asleep unintentionally in the day, while talking, eating or driving. Daytime sleepiness that strong needs medical checking promptly.", bodyAr: "نمت دون قصد في النهار، أثناء الكلام أو الأكل أو القيادة. نعاس نهاري بهذه القوة يحتاج فحصاً طبياً سريعاً."),
        ],
      ),
      RichTopic(
        id: "sl_light",
        titleEn: "Morning light, evening dark",
        titleAr: "ضوء الصباح وظلام المساء",
        summaryEn: "Light is the strongest clock signal.",
        summaryAr: "الضوء أقوى إشارة للساعة الداخلية.",
        minutes: 2,
        isFree: false,
        sourceLabel: srcNhsInsomniaLabel,
        sourceUrl: srcNhsInsomniaUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Bright light soon after waking tells the brain the day has started. That makes sleepiness arrive at a steadier time at night. Dim evenings protect that signal.", bodyAr: "الضوء القوي بعد الاستيقاظ بقليل يخبر الدماغ أن اليوم بدأ. هذا يجعل النعاس يأتي في وقت أثبت ليلاً. أمسيات خافتة تحمي تلك الإشارة."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Walk outside within an hour of waking when you can, even on cloudy days. At night, lower lights and use night settings on screens.", bodyAr: "امشي خارجاً خلال ساعة من الاستيقاظ متى استطعت، حتى في الأيام الغائمة. ليلاً، خففي الأضواء واستخدمي وضع الليل في الشاشات."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Mark morning walk days and compare energy at midday and sleep that night. Light often helps mood and energy before it helps sleep.", bodyAr: "علّمي أيام مشي الصباح وقارني طاقة الظهر ونوم تلك الليلة. الضوء غالباً يساعد المزاج والطاقة قبل أن يساعد النوم."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Your sleep time drifts later and later despite morning light, or you cannot stay awake in the evening. A clinician can check clock and mood causes.", bodyAr: "انزاح وقت نومك متأخراً أكثر فأكثر رغم ضوء الصباح، أو لم تستطيعي البقاء مستيقظة مساءً. يستطيع الطبيب فحص أسباب الساعة والمزاج."),
        ],
      ),
      RichTopic(
        id: "sl_insomnia_help",
        titleEn: "When insomnia needs treatment",
        titleAr: "عندما يحتاج الأرق علاجاً",
        summaryEn: "Structured therapy beats sleeping pills long term.",
        summaryAr: "العلاج المنظم أفضل من المنومات على المدى الطويل.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNiceLabel,
        sourceUrl: srcNiceUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما هو", bodyEn: "Insomnia is trouble falling or staying asleep that harms the day. In menopause it often mixes with sweats and anxiety. Treating only one piece may not be enough.", bodyAr: "الأرق صعوبة في بدء النوم أو البقاء نائمة تضر بالنهار. في سن اليأس يختلط غالباً بالعرق والقلق. علاج قطعة واحدة قد لا يكفي."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Use the bed for sleep, not for hours of worrying. Keep a regular wake time. Ask a clinician about CBT for insomnia, a structured therapy with lasting effect.", bodyAr: "استخدمي السرير للنوم، لا لساعات من القلق. حافظي على وقت استيقاظ منتظم. اسألي الطبيب عن العلاج المعرفي السلوكي للأرق، وهو علاج منظم ذو أثر دائم."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "For 2 weeks note bedtime, wake time, wake-ups and daytime tiredness. This sleep diary is exactly what sleep clinicians ask for first.", bodyAr: "لأسبوعين سجّلي وقت النوم ووقت الاستيقاظ ومرات الاستيقاظ وتعب النهار. مذكرة النوم هذه هي بالضبط ما يطلبه أطباء النوم أولاً."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Insomnia lasts weeks, or you rely on sleeping medicines or alcohol nightly. Discuss safer long-term options and whether menopause symptoms need treatment too.", bodyAr: "دام الأرق أسابيع، أو اعتمدت على أدوية منومة أو كحول كل ليلة. ناقشي خيارات أأمن طويلة المدى وهل أعراض سن اليأس تحتاج علاجاً أيضاً."),
        ],
      ),
    ],
  ),
  RichCategory(
    id: "mood",
    titleEn: "Mood and anxiety",
    titleAr: "المزاج والقلق",
    subtitleEn: "Low mood, new anxiety, irritability, confidence",
    subtitleAr: "مزاج منخفض وقلق جديد وعصبية وثقة",
    colorValue: 0xFFB04A6E,
    iconName: "favorite",
    topics: [
      RichTopic(
        id: "md_swings",
        titleEn: "Mood swings or low mood",
        titleAr: "تقلب المزاج أم مزاج منخفض",
        summaryEn: "Knowing which one guides the help.",
        summaryAr: "معرفة أيهما يوجه المساعدة.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفرق", bodyEn: "Mood swings rise and fall within hours or days. Low mood stays most of the day, most days, and drains interest and energy. Both are common now; they are not the same.", bodyAr: "تقلب المزاج يصعد ويهبط خلال ساعات أو أيام. المزاج المنخفض يبقى معظم اليوم، معظم الأيام، ويستنزف الاهتمام والطاقة. كلاهما شائع الآن؛ وهما ليسا الشيء نفسه."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Sleep, daylight, movement and regular meals steady mood more than willpower. Plan one small pleasant thing daily, even on flat days. Small done beats big planned.", bodyAr: "النوم وضوء النهار والحركة ووجبات منتظمة تثبّت المزاج أكثر من قوة الإرادة. خططي لشيء صغير ممتع كل يوم، حتى في الأيام الباهتة. صغير منجز أفضل من كبير مخطط."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Score mood 1 to 5 morning and evening for 2 weeks. Note sleep and period days beside it. Links to sleep or cycle become visible fast.", bodyAr: "قيّمي المزاج من 1 إلى 5 صباحاً ومساءً لأسبوعين. سجّلي النوم وأيام الدورة بجانبه. الروابط بالنوم أو الدورة تظهر بسرعة."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Low mood, loss of interest or hopelessness lasts 2 weeks or more. Seek help sooner if thoughts of harming yourself appear; that is urgent, not weakness.", bodyAr: "دام المزاج المنخفض أو فقد الاهتمام أو اليأس أسبوعين أو أكثر. اطلبي المساعدة أسرع إن ظهرت أفكار إيذاء النفس؛ هذا عاجل، لا ضعف."),
        ],
      ),
      RichTopic(
        id: "md_anxiety_new",
        titleEn: "New anxiety in your 40s and 50s",
        titleAr: "قلق جديد في الأربعينات والخمسينات",
        summaryEn: "Many women meet anxiety first now.",
        summaryAr: "كثيرات يقابلن القلق أول مرة الآن.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsAnxietyLabel,
        sourceUrl: srcNhsAnxietyUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما هو", bodyEn: "New worry, dread, racing heart or panic can start in perimenopause, even without past anxiety. Hormone shifts, poor sleep and life load all feed it.", bodyAr: "قلق جديد أو خوف أو خفقان أو هلع قد يبدأ في ما قبل انقطاع الطمث، حتى دون قلق سابق. تغير الهرمونات وسوء النوم وحمل الحياة كلها تغذيه."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Slow the out-breath during a surge: breathe out longer than you breathe in. Regular movement and less caffeine lower the baseline. Talking to one trusted person helps.", bodyAr: "أبطئي الزفير أثناء الموجة: أخرجي النفس أطول مما تدخلينه. الحركة المنتظمة وكافيين أقل يخفضان الأساس. الكلام مع شخص موثوق واحد يساعد."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note anxiety peaks with time, place, sleep the night before and caffeine. Panic that looks random often has a pattern underneath.", bodyAr: "سجّلي ذروات القلق مع الوقت والمكان ونوم الليلة السابقة والكافيين. الهلع الذي يبدو عشوائياً غالباً تحته نمط."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Anxiety stops you working, driving, shopping or leaving home. Also ask if panic comes with chest pain or breathlessness, so physical causes are checked.", bodyAr: "منعك القلق من العمل أو القيادة أو التسوق أو الخروج من البيت. واسألي أيضاً إن جاء الهلع مع ألم صدر أو ضيق نفس، حتى تُفحص الأسباب الجسدية."),
        ],
      ),
      RichTopic(
        id: "md_irritability",
        titleEn: "Irritability and snapping",
        titleAr: "العصبية وسرعة الانفعال",
        summaryEn: "A shorter fuse has reasons, and tools.",
        summaryAr: "لفتيل أقصر أسباب، وأدوات.",
        minutes: 3,
        isFree: false,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Broken sleep, pain, heat and hormone shifts lower patience. Snapping then feeling guilt is a common loop. It is a symptom pattern, not a character verdict.", bodyAr: "النوم المتقطع والألم والحرارة وتغير الهرمونات تخفض الصبر. الانفعال ثم الشعور بالذنب حلقة شائعة. إنه نمط عرض، لا حكم على الشخصية."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Pause before replying: water, fresh air, 10 slow breaths. Warn family of hard days in plain words. Repair quickly after snapping; a short apology resets the house.", bodyAr: "توقفي قبل الرد: ماء، هواء نقي، 10 أنفاس بطيئة. حذّري العائلة من الأيام الصعبة بكلمات بسيطة. أصلحي بسرعة بعد الانفعال؛ اعتذار قصير يعيد هدوء البيت."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Mark irritable days beside sleep score and flash count. Many women find sleep, not people, is the main trigger.", bodyAr: "علّمي أيام العصبية بجانب درجة النوم وعدد الهبات. كثيرات يجدن النوم، لا الناس، هو المحفز الرئيسي."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Anger feels out of control, or relationships and work are being damaged. Discuss mood, sleep and menopause treatment options together.", bodyAr: "بدا الغضب خارج السيطرة، أو تضررت العلاقات والعمل. ناقشي المزاج والنوم وخيارات علاج سن اليأس معاً."),
        ],
      ),
      RichTopic(
        id: "md_stress_load",
        titleEn: "The midlife load is real",
        titleAr: "حمل منتصف العمر حقيقي",
        summaryEn: "Work, parents, children, money, body.",
        summaryAr: "عمل ووالدان وأبناء ومال وجسم.",
        minutes: 3,
        isFree: false,
        sourceLabel: srcNhsAnxietyLabel,
        sourceUrl: srcNhsAnxietyUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Menopause often arrives with caring for parents, teenagers, senior work roles and money pressure. Symptoms land on a full plate. Load is part of the picture, not an excuse.", bodyAr: "يأتي سن اليأس غالباً مع رعاية والدين ومراهقين وأدوار عمل كبيرة وضغط مال. الأعراض تنزل على طبق ممتلئ. الحمل جزء من الصورة، لا عذر."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "List your loads and mark one you can share, delay or drop this month. Protect one recovery slot weekly as firmly as a work meeting.", bodyAr: "اكتبي أحمالك وعلّمي واحداً تستطيعين مشاركته أو تأجيله أو تركه هذا الشهر. احمي موعد استراحة أسبوعياً بحزم اجتماع عمل."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Score stress 1 to 5 beside mood and sleep. If stress predicts bad nights, stress work is sleep work too.", bodyAr: "قيّمي التوتر من 1 إلى 5 بجانب المزاج والنوم. إن تنبأ التوتر بليالٍ سيئة، فعمل التوتر عمل نوم أيضاً."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "You cannot cope with daily tasks, or crying and dread fill most days. Support and treatment options exist; asking early works better.", bodyAr: "لم تستطيعي تدبر المهام اليومية، أو ملأ البكاء والخوف معظم الأيام. الدعم وخيارات العلاج موجودة؛ الطلب المبكر أنفع."),
        ],
      ),
      RichTopic(
        id: "md_movement_mood",
        titleEn: "Movement and daylight for mood",
        titleAr: "الحركة وضوء النهار للمزاج",
        summaryEn: "Small daily doses beat rare big efforts.",
        summaryAr: "جرعات يومية صغيرة أفضل من جهود نادرة كبيرة.",
        minutes: 2,
        isFree: false,
        sourceLabel: srcNhsDepressionLabel,
        sourceUrl: srcNhsDepressionUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Regular movement lifts mood and anxiety for many people, and daylight steadies sleep. The effect builds over weeks. It supports treatment; it does not replace needed care.", bodyAr: "الحركة المنتظمة ترفع المزاج والقلق لكثيرين، وضوء النهار يثبّت النوم. الأثر يبنى عبر أسابيع. إنها تدعم العلاج؛ لا تحل محل رعاية لازمة."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Walk 20 to 30 minutes most days, ideally in morning light. On hard days, 10 minutes still counts. Walk with a friend if company helps you go.", bodyAr: "امشي 20 إلى 30 دقيقة معظم الأيام، ويفضل في ضوء الصباح. في الأيام الصعبة، 10 دقائق تُحسب أيضاً. امشي مع صديقة إن ساعدتك الصحبة على الخروج."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Mark walk days and mood score that evening. After 3 weeks, judge by your own numbers, not by one good or bad day.", bodyAr: "علّمي أيام المشي ودرجة المزاج ذلك المساء. بعد 3 أسابيع، احكمي بأرقامك أنت، لا بيوم واحد جيد أو سيئ."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Mood stays low despite sleep, movement and support. Ask about talking therapy and other options; needing more help is common and treatable.", bodyAr: "بقي المزاج منخفضاً رغم النوم والحركة والدعم. اسألي عن العلاج بالكلام وخيارات أخرى؛ الحاجة لمساعدة أكبر شائعة وقابلة للعلاج."),
        ],
      ),
      RichTopic(
        id: "md_depression_signs",
        titleEn: "Depression signs to act on",
        titleAr: "علامات اكتئاب تحتاج تصرفاً",
        summaryEn: "Early help works better than waiting.",
        summaryAr: "المساعدة المبكرة أنفع من الانتظار.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsDepressionLabel,
        sourceUrl: srcNhsDepressionUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما هي", bodyEn: "Depression is more than a bad week: low mood, loss of interest, poor sleep or appetite, low energy and self-blame, most days. It can overlap with menopause symptoms.", bodyAr: "الاكتئاب أكثر من أسبوع سيئ: مزاج منخفض وفقد اهتمام وسوء نوم أو شهية وطاقة قليلة ولوم ذات، معظم الأيام. قد يتداخل مع أعراض سن اليأس."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Keep simple routines: wake time, daylight, meals, one contact with a person. Tell someone you trust how you feel. Small structure carries you while help starts.", bodyAr: "حافظي على روتين بسيط: وقت استيقاظ وضوء نهار ووجبات وتواصل واحد مع شخص. أخبري من تثقين به بشعورك. بنية صغيرة تحملك بينما تبدأ المساعدة."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note mood, interest, sleep and appetite daily for 2 weeks. A clear record helps a clinician judge severity and urgency with you.", bodyAr: "سجّلي المزاج والاهتمام والنوم والشهية يومياً لأسبوعين. سجل واضح يساعد الطبيب على تقدير الشدة والإلحاح معك."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Signs last 2 weeks, worsen, or include thoughts of harming yourself. Thoughts of harm need same-day urgent help from local emergency or crisis services.", bodyAr: "دامت العلامات أسبوعين، أو ساءت، أو شملت أفكار إيذاء النفس. أفكار الإيذاء تحتاج مساعدة عاجلة في اليوم نفسه من الطوارئ أو خدمات الأزمات المحلية."),
        ],
      ),
    ],
  ),
  RichCategory(
    id: "brain_fog",
    titleEn: "Brain fog and memory",
    titleAr: "ضباب الدماغ والذاكرة",
    subtitleEn: "Words, focus, lists and confidence at work",
    subtitleAr: "الكلمات والتركيز والقوائم والثقة في العمل",
    colorValue: 0xFF2F7A72,
    iconName: "psychology",
    topics: [
      RichTopic(
        id: "bf_words",
        titleEn: "Losing words mid-sentence",
        titleAr: "ضياع الكلمات وسط الجملة",
        summaryEn: "Common, frustrating, usually temporary.",
        summaryAr: "شائع ومحبط، وعادة مؤقت.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Many women lose a name or word mid-sentence in perimenopause. Poor sleep and anxiety make word-finding worse. For most, it improves after the transition.", bodyAr: "كثيرات يفقدن اسماً أو كلمة وسط الجملة في ما قبل انقطاع الطمث. سوء النوم والقلق يزيدان صعوبة إيجاد الكلمات. لمعظمهن، يتحسن بعد المرحلة."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Pause and describe the word instead of freezing. A calm sentence such as asking for a second works. Panic blocks words more than the fog itself.", bodyAr: "توقفي وصفي الكلمة بدل التجمد. جملة هادئة كطلب ثانية تنفع. الذعر يحجب الكلمات أكثر من الضباب نفسه."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note word-loss moments beside sleep score. If they cluster after bad nights, sleep is your first lever. Note any other new thinking changes too.", bodyAr: "سجّلي لحظات ضياع الكلمات بجانب درجة النوم. إن تجمعت بعد ليالٍ سيئة، فالنوم رافعتك الأولى. سجّلي أي تغيرات تفكير جديدة أخرى أيضاً."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Word problems come with weakness, facial droop, or sudden confusion. Those are emergency signs. Slowly worsening memory also deserves a check.", bodyAr: "جاءت مشاكل الكلمات مع ضعف أو تدلي وجه أو تشوش مفاجئ. هذه علامات طارئة. ذاكرة تسوء ببطء تستحق فحصاً أيضاً."),
        ],
      ),
      RichTopic(
        id: "bf_focus_work",
        titleEn: "Focus at work again",
        titleAr: "التركيز في العمل مجدداً",
        summaryEn: "Work in shorter, protected blocks.",
        summaryAr: "اعملي في فترات أقصر ومحمية.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما المشكلة", bodyEn: "Attention and working memory often dip when sleep is broken. Long unbroken tasks feel much harder. This is a load problem, not lost ability.", bodyAr: "الانتباه والذاكرة العاملة غالباً ينخفضان حين يتقطع النوم. المهام الطويلة بلا فواصل تبدو أصعب بكثير. هذه مشكلة حمل، لا قدرة ضائعة."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Work in 25-minute blocks with short breaks. Put hard tasks at your sharpest hour. Silence notifications during a block; one task at a time.", bodyAr: "اعملي في فترات 25 دقيقة مع فواصل قصيرة. ضعي المهام الصعبة في ساعتك الأصفى. أسكتي الإشعارات أثناء الفترة؛ مهمة واحدة كل مرة."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note your sharpest and foggiest hours for 1 week. Plan meetings and deep work around that pattern where you can.", bodyAr: "سجّلي ساعاتك الأصفى والأكثر ضباباً لأسبوع. خططي الاجتماعات والعمل العميق حول ذلك النمط متى استطعت."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Focus problems threaten your job or safety, such as errors while driving. Discuss sleep, mood, thyroid and menopause options with a clinician.", bodyAr: "هددت مشاكل التركيز عملك أو سلامتك، كأخطاء أثناء القيادة. ناقشي النوم والمزاج والغدة وخيارات سن اليأس مع الطبيب."),
        ],
      ),
      RichTopic(
        id: "bf_systems",
        titleEn: "Memory systems that carry you",
        titleAr: "أنظمة ذاكرة تحملك",
        summaryEn: "Write it once, trust the system.",
        summaryAr: "اكتبي مرة، وثقي بالنظام.",
        minutes: 2,
        isFree: false,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Holding everything in your head is the first thing fog breaks. External systems, lists and fixed places, do not get tired. Using them is skill, not surrender.", bodyAr: "حمل كل شيء في رأسك أول ما يكسره الضباب. الأنظمة الخارجية، القوائم والأماكن الثابتة، لا تتعب. استخدامها مهارة، لا استسلام."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Keep one list, not five. Keys, glasses and bag get one home each. Say the action aloud as you do it: locking the door, turning off the stove.", bodyAr: "احتفظي بقائمة واحدة، لا خمس. للمفاتيح والنظارة والحقيبة مكان واحد لكل منها. قولي الفعل بصوت عالٍ وأنت تفعلينه: أغلق الباب، أطفئ الموقد."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Count forgotten items weekly. Watch the count fall as systems settle. Progress you can count rebuilds confidence.", bodyAr: "عدّي الأشياء المنسية أسبوعياً. راقبي العدد ينخفض مع ثبات الأنظمة. تقدم تعدّينه يعيد بناء الثقة."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "You forget whole conversations, get lost in familiar places, or family notices clear change. Those need prompt assessment, not lists alone.", bodyAr: "نسيت محادثات كاملة، أو ضعت في أماكن مألوفة، أو لاحظت العائلة تغيراً واضحاً. هذه تحتاج تقييماً سريعاً، لا قوائم فقط."),
        ],
      ),
      RichTopic(
        id: "bf_multitask",
        titleEn: "The multitasking myth",
        titleAr: "خرافة تعدد المهام",
        summaryEn: "Switching tasks is what fog punishes.",
        summaryAr: "التنقل بين المهام ما يعاقبه الضباب.",
        minutes: 2,
        isFree: true,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الحقيقة", bodyEn: "Brains switch between tasks; they do not truly do two thinking tasks at once. Each switch costs time and errors. Fog makes that cost much bigger.", bodyAr: "الدماغ يتنقل بين المهام؛ لا يفعل مهمتي تفكير معاً حقاً. كل تنقل يكلف وقتاً وأخطاء. الضباب يجعل تلك الكلفة أكبر بكثير."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Finish or park one task before starting the next. Park means writing the next step down. Close extra tabs, literal and mental.", bodyAr: "أنهي مهمة أو أوقفيها مؤقتاً قبل بدء التالية. الإيقاف يعني كتابة الخطوة التالية. أغلقي التبويبات الزائدة، الحقيقية والذهنية."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note errors on heavy switching days versus single-task days. Your own comparison persuades better than advice.", bodyAr: "سجّلي الأخطاء في أيام التنقل الثقيل مقابل أيام المهمة الواحدة. مقارنتك أنت تقنع أكثر من النصيحة."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Even single simple tasks become hard most days. That level of change deserves medical review of sleep, mood and other causes.", bodyAr: "أصبحت حتى المهام البسيطة الواحدة صعبة معظم الأيام. هذا المستوى من التغير يستحق مراجعة طبية للنوم والمزاج وأسباب أخرى."),
        ],
      ),
      RichTopic(
        id: "bf_sleep_link",
        titleEn: "Sleep first, brain second",
        titleAr: "النوم أولاً، الدماغ ثانياً",
        summaryEn: "Fog often follows the night before.",
        summaryAr: "الضباب غالباً يتبع الليلة السابقة.",
        minutes: 3,
        isFree: false,
        sourceLabel: srcNhsInsomniaLabel,
        sourceUrl: srcNhsInsomniaUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الرابط", bodyEn: "Memory and focus depend on unbroken sleep. Night sweats fragment sleep, then fog fills the day. Treating sweats and sleep often clears thinking.", bodyAr: "الذاكرة والتركيز يعتمدان على نوم غير متقطع. العرق الليلي يقطّع النوم، ثم يملأ الضباب النهار. علاج العرق والنوم غالباً يصفّي التفكير."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Protect sleep before buying brain products: cool room, regular wake time, morning light. A short walk clears fog better than another coffee for many women.", bodyAr: "احمي النوم قبل شراء منتجات للدماغ: غرفة باردة ووقت استيقاظ منتظم وضوء صباح. مشي قصير يصفّي الضباب أفضل من قهوة أخرى لكثيرات."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Score fog 1 to 5 at midday beside last night sleep score. Two weeks usually shows the link clearly.", bodyAr: "قيّمي الضباب من 1 إلى 5 ظهراً بجانب درجة نوم الليلة الماضية. أسبوعان عادة يوضحان الرابط."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Fog stays heavy even after sleep improves for weeks. Ask about thyroid, mood, medicines and menopause treatment in one review.", bodyAr: "بقي الضباب ثقيلاً حتى بعد تحسن النوم لأسابيع. اسألي عن الغدة والمزاج والأدوية وعلاج سن اليأس في مراجعة واحدة."),
        ],
      ),
      RichTopic(
        id: "bf_when_check",
        titleEn: "When memory needs a check",
        titleAr: "عندما تحتاج الذاكرة فحصاً",
        summaryEn: "Normal fog versus warning signs.",
        summaryAr: "ضباب طبيعي مقابل علامات تحذير.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNiceLabel,
        sourceUrl: srcNiceUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What is common", titleAr: "ما الشائع", bodyEn: "Forgetting why you entered a room, then remembering, is common and usually harmless. So is losing a word and finding it later. Worry alone does not mean dementia.", bodyAr: "نسيان سبب دخول غرفة، ثم التذكر، شائع وعادة غير مؤذٍ. وكذلك ضياع كلمة وإيجادها لاحقاً. القلق وحده لا يعني خرفاً."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Keep brain load sane: sleep, movement, hearing and vision checks, and treating mood. Social and mental activity you enjoy also support brain health.", bodyAr: "أبقي حمل الدماغ معقولاً: نوم وحركة وفحص سمع ونظر وعلاج مزاج. النشاط الاجتماعي والذهني الذي تستمتعين به يدعم صحة الدماغ أيضاً."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Write examples with dates, good and bad. Examples help a clinician judge far better than a general fear. Ask family what they notice, kindly.", bodyAr: "اكتبي أمثلة بتواريخ، جيدة وسيئة. الأمثلة تساعد الطبيب على الحكم أفضل بكثير من خوف عام. اسألي العائلة عما تلاحظه، بلطف."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Memory loss disrupts daily life, repeats questions often, or worsens steadily. Sudden confusion, weakness or speech change is an emergency.", bodyAr: "عطّل فقد الذاكرة الحياة اليومية، أو كرر الأسئلة كثيراً، أو ساء بثبات. التشوش المفاجئ أو الضعف أو تغير الكلام طارئ."),
        ],
      ),
    ],
  ),
  RichCategory(
    id: "periods",
    titleEn: "Periods and cycle changes",
    titleAr: "الدورة وتغيراتها",
    subtitleEn: "Shorter, skipped, heavier, then stopping",
    subtitleAr: "أقصر، متخطاة، أغزر، ثم توقف",
    colorValue: 0xFF9C4A5A,
    iconName: "calendar_month",
    topics: [
      RichTopic(
        id: "pd_shorter",
        titleEn: "Cycles getting shorter",
        titleAr: "دورات تصبح أقصر",
        summaryEn: "Often the first sign, years before the last period.",
        summaryAr: "غالباً أول علامة، قبل آخر دورة بسنوات.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsIrregularPeriodsLabel,
        sourceUrl: srcNhsIrregularPeriodsUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "In early perimenopause cycles often shorten by several days. Periods may come every 21 to 25 days for a while. Later, gaps usually grow longer instead.", bodyAr: "في بدء ما قبل انقطاع الطمث تقصر الدورات غالباً بعدة أيام. قد تأتي الدورة كل 21 إلى 25 يوماً لفترة. لاحقاً، تكبر الفجوات عادة بدل ذلك."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Carry supplies earlier than you expect to need them. Plan travel and events with a buffer. Predictability returns as a habit, not a cycle.", bodyAr: "احملي مستلزمات أبكر مما تتوقعين الحاجة إليها. خططي السفر والمناسبات بهامش أمان. القدرة على التوقع تعود كعادة، لا كدورة."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Record the first day of each period. Cycle length over 6 months shows the stage better than any single month.", bodyAr: "سجّلي أول يوم من كل دورة. طول الدورة عبر 6 أشهر يوضح المرحلة أفضل من أي شهر واحد."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Cycles change suddenly with pain, very heavy bleeding, or bleeding between periods. Also ask if changes start well before age 45.", bodyAr: "تغيرت الدورات فجأة مع ألم، أو نزيف غزير جداً، أو نزيف بين الدورات. واسألي أيضاً إن بدأت التغيرات قبل سن 45 بوقت طويل."),
        ],
      ),
      RichTopic(
        id: "pd_skipped",
        titleEn: "Skipped months, then bleeding again",
        titleAr: "أشهر متخطاة، ثم نزيف مجدداً",
        summaryEn: "Gaps do not mean it is finished.",
        summaryAr: "الفجوات لا تعني الانتهاء.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Later in perimenopause, months may be skipped, then bleeding returns. Ovulation becomes unpredictable. Menopause itself is confirmed after 12 months with no period.", bodyAr: "لاحقاً في ما قبل انقطاع الطمث، قد تُتخطى أشهر، ثم يعود النزيف. تصبح الإباضة غير متوقعة. سن اليأس نفسه يُؤكد بعد 12 شهراً بلا دورة."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Keep supplies in your bag even after long gaps. Note symptoms during gaps; flashes often rise then. Do not assume pregnancy is impossible yet.", bodyAr: "أبقي مستلزمات في حقيبتك حتى بعد فجوات طويلة. سجّلي الأعراض أثناء الفجوات؛ الهبات غالباً ترتفع حينها. لا تفترضي أن الحمل مستحيل بعد."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Track gap length in days and what symptoms fill the gap. The longest gap so far is a useful fact at appointments.", bodyAr: "سجّلي طول الفجوة بالأيام وما يملؤها من أعراض. أطول فجوة حتى الآن حقيقة مفيدة في المواعيد."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Bleeding returns after 12 months with no period. That is postmenopausal bleeding and always needs prompt checking. Do not wait and watch it.", bodyAr: "عاد النزيف بعد 12 شهراً بلا دورة. هذا نزيف بعد سن اليأس ويحتاج دائماً فحصاً سريعاً. لا تنتظري وتراقبيه."),
        ],
      ),
      RichTopic(
        id: "pd_heavy",
        titleEn: "Heavy or flooding periods",
        titleAr: "دورات غزيرة أو فيضانية",
        summaryEn: "Common now, but not to simply endure.",
        summaryAr: "شائعة الآن، لكن لا تُتحمل فقط.",
        minutes: 3,
        isFree: false,
        sourceLabel: srcNhsHeavyPeriodsLabel,
        sourceUrl: srcNhsHeavyPeriodsUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما هي", bodyEn: "Periods can become heavier in perimenopause, with clots and flooding. Fibroids and other causes also become more likely. Heavy bleeding can cause anaemia and deep tiredness.", bodyAr: "قد تصبح الدورات أغزر في ما قبل انقطاع الطمث، مع خثرات وفيضان. الألياف وأسباب أخرى تصبح أرجح أيضاً. النزيف الغزير قد يسبب فقر دم وتعباً عميقاً."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Use the protection you trust and keep spares at work and in the car. Rest on flooding days where you can. Plan demanding days away from expected heavy days.", bodyAr: "استخدمي الحماية التي تثقين بها واحتفظي باحتياطي في العمل والسيارة. ارتاحي في أيام الفيضان متى استطعت. خططي الأيام المتطلبة بعيداً عن أيام الغزارة المتوقعة."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Count pads or tampons per day, clot size, and nights you wake to change. Numbers persuade; heavy as a word alone often does not.", bodyAr: "عدّي الفوط أو السدادات يومياً وحجم الخثرات وليالي الاستيقاظ للتغيير. الأرقام تقنع؛ كلمة غزير وحدها غالباً لا تقنع."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "You soak protection hourly, pass large clots, feel dizzy or breathless, or bleed over 7 days. Ask about anaemia checks and treatment options.", bodyAr: "بلّلت الحماية كل ساعة، أو مررت خثرات كبيرة، أو شعرت بدوار أو ضيق نفس، أو نزفت أكثر من 7 أيام. اسألي عن فحص فقر الدم وخيارات العلاج."),
        ],
      ),
      RichTopic(
        id: "pd_spotting",
        titleEn: "Spotting between periods",
        titleAr: "تنقيط بين الدورات",
        summaryEn: "Note it, date it, mention it.",
        summaryAr: "سجّليه، أرّخيه، اذكريه.",
        minutes: 3,
        isFree: false,
        sourceLabel: srcNhsIrregularPeriodsLabel,
        sourceUrl: srcNhsIrregularPeriodsUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما هو", bodyEn: "Light spotting can happen as cycles become irregular. It can also come from the cervix, polyps, infection or other causes. Pattern and timing guide checking.", bodyAr: "تنقيط خفيف قد يحدث مع اضطراب الدورات. قد يأتي أيضاً من عنق الرحم أو سلائل أو التهاب أو أسباب أخرى. النمط والتوقيت يوجهان الفحص."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Use a liner and note colour and amount in simple words. Keep cervical screening up to date as invited. Do not blame every spot on menopause without noting it.", bodyAr: "استخدمي فوطة يومية وسجّلي اللون والكمية بكلمات بسيطة. حافظي على مسحة عنق الرحم في موعدها كما تُدعين. لا تلومي كل تنقيط على سن اليأس دون تسجيله."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Date every spotting day and whether it followed sex. Bleeding after sex is a specific fact clinicians always want to know.", bodyAr: "أرّخي كل يوم تنقيط وهل تبع العلاقة الزوجية. النزيف بعد العلاقة حقيقة محددة يريدها الأطباء دائماً."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Spotting repeats, follows sex, comes with pain or unusual discharge, or happens after menopause. Ask promptly rather than at a routine visit months away.", bodyAr: "تكرر التنقيط، أو تبع العلاقة، أو جاء مع ألم أو إفراز غير معتاد، أو حدث بعد سن اليأس. اسألي قريباً لا في زيارة عادية بعد أشهر."),
        ],
      ),
      RichTopic(
        id: "pd_twelve_months",
        titleEn: "The 12-month rule",
        titleAr: "قاعدة 12 شهراً",
        summaryEn: "How menopause itself is confirmed.",
        summaryAr: "كيف يُؤكد سن اليأس نفسه.",
        minutes: 2,
        isFree: false,
        sourceLabel: srcNiceLabel,
        sourceUrl: srcNiceUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما هي", bodyEn: "Menopause is the last period, confirmed looking back after 12 months with no bleeding. Before that point, the stage is perimenopause, however strong symptoms feel.", bodyAr: "سن اليأس هو آخر دورة، يُؤكد بالنظر للخلف بعد 12 شهراً بلا نزيف. قبل تلك النقطة، المرحلة ما قبل انقطاع الطمث، مهما قويت الأعراض."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Mark your last period date and count months from it. Keep tracking symptoms after periods stop; flashes and sleep issues can continue.", bodyAr: "علّمي تاريخ آخر دورة وعدّي الأشهر منه. واصلي تسجيل الأعراض بعد توقف الدورات؛ الهبات ومشاكل النوم قد تستمر."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Track months since last period beside symptom scores. Stage plus symptoms together guide conversations about treatment and bone health.", bodyAr: "سجّلي الأشهر منذ آخر دورة بجانب درجات الأعراض. المرحلة مع الأعراض معاً يوجهان أحاديث العلاج وصحة العظام."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Any bleeding happens after the 12-month point, even one spot. Also ask if periods stop before age 45, or before 40 at the latest.", bodyAr: "حدث أي نزيف بعد نقطة 12 شهراً، حتى بقعة واحدة. واسألي أيضاً إن توقفت الدورات قبل سن 45، أو قبل 40 على أبعد حد."),
        ],
      ),
      RichTopic(
        id: "pd_contraception",
        titleEn: "Contraception still matters",
        titleAr: "منع الحمل ما زال يهم",
        summaryEn: "Pregnancy can still happen in perimenopause.",
        summaryAr: "الحمل قد يحدث في ما قبل انقطاع الطمث.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNiceLabel,
        sourceUrl: srcNiceUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Ovulation becomes irregular, not absent. Pregnancy is less likely but still possible until menopause is confirmed. HRT is not contraception.", bodyAr: "تصبح الإباضة غير منتظمة، لا غائبة. الحمل أقل احتمالاً لكنه ممكن حتى يُؤكد سن اليأس. العلاج الهرموني ليس منع حمل."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Discuss contraception choices with a clinician, including how they interact with bleeding patterns and symptom treatment. Some options also help heavy periods.", bodyAr: "ناقشي خيارات منع الحمل مع الطبيب، بما فيها تفاعلها مع نمط النزيف وعلاج الأعراض. بعض الخيارات تساعد الدورات الغزيرة أيضاً."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Track period dates even when using contraception that changes bleeding. Note the method name and start date for appointments.", bodyAr: "سجّلي تواريخ الدورة حتى مع وسيلة تغير النزيف. سجّلي اسم الوسيلة وتاريخ بدئها للمواعيد."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "A period is missed and pregnancy is possible, or contraception side effects trouble you. Ask when it is safe for you personally to stop contraception.", bodyAr: "فاتت دورة والحمل ممكن، أو أزعجتك آثار الوسيلة الجانبية. اسألي متى يكون آمناً لك شخصياً إيقاف منع الحمل."),
        ],
      ),
    ],
  ),
  RichCategory(
    id: "bone",
    titleEn: "Bone strength",
    titleAr: "قوة العظام",
    subtitleEn: "Silent loss, strong habits, fracture prevention",
    subtitleAr: "فقد صامت وعادات قوية ومنع الكسور",
    colorValue: 0xFF6E6259,
    iconName: "health_and_safety",
    topics: [
      RichTopic(
        id: "bn_silent",
        titleEn: "Bone loss is silent",
        titleAr: "فقد العظام صامت",
        summaryEn: "No pain warns you; habits protect you.",
        summaryAr: "لا ألم يحذرك؛ العادات تحميك.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsOsteoporosisLabel,
        sourceUrl: srcNhsOsteoporosisUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Bone thins faster in the years around menopause as oestrogen falls. Thinning bone causes no pain by itself. A fracture from a small fall may be the first sign.", bodyAr: "ترق العظام أسرع في السنوات حول سن اليأس مع انخفاض الإستروجين. العظم الرقيق لا يسبب ألماً بذاته. كسر من سقوط صغير قد يكون أول علامة."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Weight-bearing movement, enough calcium from food, vitamin D from sunlight and food, and not smoking all support bone. Discuss supplements and treatment with a clinician, not adverts.", bodyAr: "حركة تحمل الوزن وكالسيوم كافٍ من الطعام وفيتامين د من الشمس والطعام وترك التدخين كلها تدعم العظم. ناقشي المكملات والعلاج مع الطبيب، لا الإعلانات."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note family hip fractures, past fractures, smoking, and medicines that affect bone. This list shapes your fracture risk discussion.", bodyAr: "سجّلي كسور ورك العائلة وكسورك السابقة والتدخين وأدوية تؤثر في العظم. هذه القائمة تشكل نقاش خطر الكسر لديك."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "You fracture from a minor fall, lose height, or develop a stoop. Also ask about bone risk if menopause came early.", bodyAr: "كُسر عظم من سقوط بسيط، أو فقدت طولاً، أو ظهر انحناء ظهر. واسألي عن خطر العظام إن جاء سن اليأس مبكراً."),
        ],
      ),
      RichTopic(
        id: "bn_food",
        titleEn: "Calcium and vitamin D from food",
        titleAr: "الكالسيوم وفيتامين د من الطعام",
        summaryEn: "Everyday foods first, questions second.",
        summaryAr: "أطعمة يومية أولاً، وأسئلة ثانياً.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsOsteoporosisLabel,
        sourceUrl: srcNhsOsteoporosisUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Calcium builds bone; vitamin D helps the body use it. Dairy, fortified foods, leafy greens, beans and fish with bones all contribute. Variety beats one magic food.", bodyAr: "الكالسيوم يبني العظم؛ وفيتامين د يساعد الجسم على استخدامه. الألبان والأطعمة المدعمة والخضار الورقية والبقول والسمك بعظمه كلها تساهم. التنوع أفضل من طعام سحري واحد."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Add a calcium food to each meal: yoghurt at breakfast, cheese or beans at lunch, greens at dinner. Get safe daylight on skin when season allows.", bodyAr: "أضيفي طعام كالسيوم لكل وجبة: لبن في الفطور، جبن أو بقول في الغداء، خضار في العشاء. خذي ضوء نهار آمناً على الجلد متى سمح الموسم."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Tick calcium foods for 1 week without judging. Most women find 1 meal is always missing it. Fix that meal first.", bodyAr: "علّمي أطعمة الكالسيوم لأسبوع دون حكم. معظم النساء يجدن وجبة واحدة دائماً بلا كالسيوم. أصلحي تلك الوجبة أولاً."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "You avoid dairy, rarely see sun, cover skin fully, or have gut problems. Ask whether testing or supplements suit you personally.", bodyAr: "تجنبت الألبان، أو نادراً رأيت الشمس، أو غطيت الجلد كلياً، أو لديك مشاكل أمعاء. اسألي هل الفحص أو المكملات تناسبك شخصياً."),
        ],
      ),
      RichTopic(
        id: "bn_strength",
        titleEn: "Strength and balance training",
        titleAr: "تدريب القوة والتوازن",
        summaryEn: "Muscle protects bone and prevents falls.",
        summaryAr: "العضلات تحمي العظم وتمنع السقوط.",
        minutes: 3,
        isFree: false,
        sourceLabel: srcNhsOsteoporosisLabel,
        sourceUrl: srcNhsOsteoporosisUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Bone responds to load: walking, stairs, resistance exercise. Balance training cuts fall risk. Together they protect against fracture better than either alone.", bodyAr: "العظم يستجيب للحمل: مشي ودرج وتمارين مقاومة. تدريب التوازن يقلل خطر السقوط. معاً يحميان من الكسر أفضل من كل وحده."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Start with sit-to-stand from a chair, wall press-ups and heel raises, a few times weekly. Hold support for balance practice. Build slowly; form beats weight.", bodyAr: "ابدئي بالجلوس والقيام من كرسي ودفع الحائط ورفع الكعبين، مرات أسبوعياً. أمسكي دعماً لتدريب التوازن. تقدمي ببطء؛ الشكل الصحيح أفضل من الوزن."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note sessions weekly and how many sit-to-stands you can do. Rising numbers show strength returning, even before weight or shape changes.", bodyAr: "سجّلي الجلسات أسبوعياً وكم مرة تقومين من الكرسي. أرقام صاعدة تظهر عودة القوة، حتى قبل تغير الوزن أو الشكل."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Exercise causes chest pain, severe breathlessness, or joint swelling. Ask for physiotherapy guidance if you already have osteoporosis or past fractures.", bodyAr: "سبب التمرين ألم صدر أو ضيق نفس شديداً أو تورم مفصل. اطلبي إرشاد علاج طبيعي إن لديك هشاشة عظام أو كسور سابقة."),
        ],
      ),
      RichTopic(
        id: "bn_falls_home",
        titleEn: "Fall-proof your home",
        titleAr: "اجعلي بيتك آمناً من السقوط",
        summaryEn: "Most fractures start with a fall.",
        summaryAr: "معظم الكسور تبدأ بسقوط.",
        minutes: 2,
        isFree: false,
        sourceLabel: srcNhsOsteoporosisLabel,
        sourceUrl: srcNhsOsteoporosisUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Thin bone plus a fall equals fracture risk. Night trips to the bathroom, loose rugs and poor lighting are classic traps. Small fixes remove big risks.", bodyAr: "عظم رقيق مع سقوط يساوي خطر كسر. زيارات الحمام ليلاً والسجاد المنزلق والإضاءة الضعيفة فخاخ كلاسيكية. إصلاحات صغيرة تزيل مخاطر كبيرة."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Add night lights on the bathroom path. Fix or remove loose rugs and trailing cords. Keep a firm handhold near bath and stairs.", bodyAr: "أضيفي أضواء ليلية في طريق الحمام. ثبّتي أو أزيلي السجاد المنزلق والأسلاك المتدلية. أبقي مسكة ثابتة قرب الحوض والدرج."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note near-falls and where they happened. A repeated spot is a fix waiting to happen. Dizziness on standing is also worth noting.", bodyAr: "سجّلي شبه السقوط وأين حدث. مكان متكرر إصلاح ينتظر التنفيذ. الدوار عند الوقوف يستحق التسجيل أيضاً."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "You fall more than once, feel dizzy standing, or fear falling daily. Ask for medicine, vision and balance review together.", bodyAr: "سقطت أكثر من مرة، أو شعرت بدوار عند الوقوف، أو خفت السقوط يومياً. اطلبي مراجعة أدوية ونظر وتوازن معاً."),
        ],
      ),
      RichTopic(
        id: "bn_dexa",
        titleEn: "What a bone density scan is",
        titleAr: "ما فحص كثافة العظام",
        summaryEn: "A short, painless scan called DEXA.",
        summaryAr: "فحص قصير بلا ألم يسمى ديكسا.",
        minutes: 3,
        isFree: false,
        sourceLabel: srcNhsOsteoporosisLabel,
        sourceUrl: srcNhsOsteoporosisUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما هو", bodyEn: "A DEXA scan measures bone density, usually at hip and spine. It is quick and painless, lying on a table. Results guide fracture risk discussion, not fear alone.", bodyAr: "فحص ديكسا يقيس كثافة العظم، عادة في الورك والعمود الفقري. سريع وبلا ألم، وأنت مستلقية على طاولة. النتائج توجه نقاش خطر الكسر، لا الخوف وحده."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Ask what your result means for your fracture risk in plain numbers. Ask what would change the plan: exercise, food, treatment, or repeat scan timing.", bodyAr: "اسألي ماذا تعني نتيجتك لخطر الكسر لديك بأرقام بسيطة. اسألي ما يغير الخطة: تمرين أو طعام أو علاج أو توقيت إعادة الفحص."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Keep scan dates and results with your health notes. Compare only scans done the same way, and ask what change counts as real.", bodyAr: "احتفظي بتواريخ الفحص ونتائجه مع ملاحظاتك الصحية. قارني فقط فحوصاً أجريت بالطريقة نفسها، واسألي أي تغير يُعد حقيقياً."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "You have risk factors but never discussed bone health: early menopause, steroids, family hip fracture, low weight, smoking. Ask whether a scan suits you.", bodyAr: "لديك عوامل خطر ولم تناقشي صحة العظام أبداً: سن يأس مبكر أو ستيرويدات أو كسر ورك عائلي أو وزن منخفض أو تدخين. اسألي هل الفحص يناسبك."),
        ],
      ),
      RichTopic(
        id: "bn_height_back",
        titleEn: "Height loss and back pain",
        titleAr: "فقد الطول وألم الظهر",
        summaryEn: "Spine fractures can be quiet.",
        summaryAr: "كسور العمود الفقري قد تكون هادئة.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsOsteoporosisLabel,
        sourceUrl: srcNhsOsteoporosisUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Small spine fractures can happen without a fall, causing height loss, stoop and back pain. Clothes fitting differently at the waist can be a clue.", bodyAr: "كسور صغيرة في العمود الفقري قد تحدث دون سقوط، مسببة فقد طول وانحناء وألم ظهر. تغير مقاس الملابس عند الخصر قد يكون دليلاً."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Measure height yearly against a wall, same time of day. Keep back and leg muscles strong with safe exercise. Lift with legs, not a rounded back.", bodyAr: "قيسي طولك سنوياً على حائط، في الوقت نفسه من اليوم. أبقي عضلات الظهر والساقين قوية بتمرين آمن. ارفعي بساقيك، لا بظهر منحنٍ."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Record height yearly and new back pain episodes with dates. Losing several centimetres over years is information, not vanity.", bodyAr: "سجّلي الطول سنوياً ونوبات ألم الظهر الجديدة بتواريخ. فقد سنتيمترات عدة عبر سنوات معلومة، لا غرور."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Height drops noticeably, back pain follows minor strain, or pain comes with leg weakness or bladder change. The last two need urgent care.", bodyAr: "انخفض الطول بوضوح، أو تبع ألم الظهر جهداً بسيطاً، أو جاء الألم مع ضعف ساق أو تغير مثانة. الأخيران يحتاجان رعاية عاجلة."),
        ],
      ),
    ],
  ),
  RichCategory(
    id: "heart",
    titleEn: "Heart and blood pressure",
    titleAr: "القلب وضغط الدم",
    subtitleEn: "Know your numbers, protect the future",
    subtitleAr: "اعرفي أرقامك واحمي المستقبل",
    colorValue: 0xFFA63D40,
    iconName: "monitor_heart",
    topics: [
      RichTopic(
        id: "ht_risk_rises",
        titleEn: "Heart risk rises after menopause",
        titleAr: "خطر القلب يرتفع بعد سن اليأس",
        summaryEn: "Protection fades; habits matter more.",
        summaryAr: "الحماية تقل؛ العادات تهم أكثر.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsHeartLabel,
        sourceUrl: srcNhsHeartUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Before menopause, women have lower heart disease rates than men. After menopause the gap closes. Blood pressure and cholesterol often rise in these years.", bodyAr: "قبل سن اليأس، معدلات مرض القلب عند النساء أقل من الرجال. بعد سن اليأس تضيق الفجوة. ضغط الدم والكوليسترول غالباً يرتفعان في هذه السنوات."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Walk briskly most days, eat more plants and fibre, limit salt and alcohol, and do not smoke. These protect heart, bone, mood and sleep together.", bodyAr: "امشي بسرعة معظم الأيام، كلي نباتات وأليافاً أكثر، قللي الملح والكحول، ولا تدخني. هذه تحمي القلب والعظم والمزاج والنوم معاً."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Keep blood pressure, cholesterol and blood sugar results with dates. Trends over years matter more than one reading.", bodyAr: "احتفظي بنتائج ضغط الدم والكوليسترول وسكر الدم بتواريخ. الاتجاهات عبر سنوات أهم من قراءة واحدة."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "You have not had blood pressure checked in over a year, or family heart disease came early. Ask for a heart risk review in plain numbers.", bodyAr: "لم يُفحص ضغطك منذ أكثر من سنة، أو جاء مرض قلب عائلي مبكراً. اطلبي مراجعة خطر قلب بأرقام بسيطة."),
        ],
      ),
      RichTopic(
        id: "ht_bp_numbers",
        titleEn: "Know your blood pressure",
        titleAr: "اعرفي ضغط دمك",
        summaryEn: "Silent, measurable, treatable.",
        summaryAr: "صامت وقابل للقياس والعلاج.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsBloodPressureLabel,
        sourceUrl: srcNhsBloodPressureUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما هو", bodyEn: "High blood pressure usually has no symptoms, yet raises stroke and heart risk. It often rises around menopause. Only measuring finds it.", bodyAr: "ضغط الدم العالي عادة بلا أعراض، لكنه يرفع خطر السكتة والقلب. غالباً يرتفع حول سن اليأس. القياس وحده يكشفه."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Measure seated, rested, arm supported, correct cuff size. Take 2 readings a minute apart and record both. Home averages guide clinicians well.", bodyAr: "قيسي جالسة ومرتاحة وذراعك مدعومة وبمقاس كفة صحيح. خذي قراءتين بفاصل دقيقة وسجّليهما. متوسطات البيت توجه الأطباء جيداً."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "For 1 week, record morning and evening readings with date and time. Bring the list, not a single best reading.", bodyAr: "لأسبوع، سجّلي قراءات صباح ومساء بالتاريخ والوقت. خذي القائمة، لا أفضل قراءة واحدة."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Readings stay high at home, or you get severe headache, chest pain or vision change with high readings. Those symptoms need urgent care.", bodyAr: "بقيت القراءات عالية في البيت، أو جاء صداع شديد أو ألم صدر أو تغير نظر مع قراءات عالية. هذه الأعراض تحتاج رعاية عاجلة."),
        ],
      ),
      RichTopic(
        id: "ht_cholesterol",
        titleEn: "Cholesterol in plain words",
        titleAr: "الكوليسترول بكلمات بسيطة",
        summaryEn: "One part of heart risk, not the whole story.",
        summaryAr: "جزء من خطر القلب، لا القصة كلها.",
        minutes: 3,
        isFree: false,
        sourceLabel: srcNhsHeartLabel,
        sourceUrl: srcNhsHeartUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما هو", bodyEn: "Cholesterol is a blood fat. Higher LDL raises artery risk over years; HDL and triglycerides add detail. Menopause often shifts levels upward.", bodyAr: "الكوليسترول دهن في الدم. ارتفاع الكوليسترول الضار يرفع خطر الشرايين عبر سنوات؛ والكوليسترول النافع والدهون الثلاثية تضيف تفاصيل. سن اليأس غالباً يرفع المستويات."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Replace some saturated fat with olive oil, nuts, beans and oily fish. Add fibre at breakfast. Movement helps the overall picture too.", bodyAr: "استبدلي بعض الدهون المشبعة بزيت الزيتون والمكسرات والبقول والسمك الدهني. أضيفي أليافاً في الفطور. الحركة تساعد الصورة كلها أيضاً."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Keep cholesterol results with dates beside blood pressure. Ask what your overall heart risk is, not only whether one number is high.", bodyAr: "احتفظي بنتائج الكوليسترول بتواريخ بجانب ضغط الدم. اسألي ما خطر قلبك الكلي، لا فقط هل رقم واحد عالٍ."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Cholesterol is very high, or close family had early heart disease. Inherited high cholesterol needs its own discussion and family advice.", bodyAr: "كان الكوليسترول عالياً جداً، أو أصيب قريب بمرض قلب مبكر. الكوليسترول العالي الوراثي يحتاج نقاشه الخاص ونصيحة للعائلة."),
        ],
      ),
      RichTopic(
        id: "ht_walking",
        titleEn: "Walking that protects the heart",
        titleAr: "مشي يحمي القلب",
        summaryEn: "Brisk, regular, built into the day.",
        summaryAr: "سريع ومنتظم ومدمج في اليوم.",
        minutes: 2,
        isFree: false,
        sourceLabel: srcNhsHeartLabel,
        sourceUrl: srcNhsHeartUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Brisk walking raises heart rate and breathing while still allowing speech. Regular brisk walking lowers heart, diabetes and mood risk. Short bouts count and add up.", bodyAr: "المشي السريع يرفع ضربات القلب والتنفس مع بقاء الكلام ممكناً. المشي السريع المنتظم يقلل خطر القلب والسكري والمزاج. الفترات القصيرة تُحسب وتتجمع."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Attach walks to anchors: after breakfast, after lunch, after dinner. Ten brisk minutes after meals also steadies blood sugar.", bodyAr: "اربطي المشي بمواعيد ثابتة: بعد الفطور وبعد الغداء وبعد العشاء. عشر دقائق سريعة بعد الوجبات تثبّت سكر الدم أيضاً."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Count brisk minutes weekly, not only steps. Watch weekly minutes grow slowly. Steady growth beats one heroic weekend.", bodyAr: "عدّي دقائق المشي السريع أسبوعياً، لا الخطوات فقط. راقبي دقائق الأسبوع تنمو ببطء. نمو ثابت أفضل من عطلة بطولية واحدة."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Walking brings chest tightness, unusual breathlessness, or pain spreading to arm or jaw. Stop and seek urgent medical advice.", bodyAr: "جلب المشي ضيق صدر أو ضيق نفس غير معتاد أو ألماً ينتشر للذراع أو الفك. توقفي واطلبي نصيحة طبية عاجلة."),
        ],
      ),
      RichTopic(
        id: "ht_smoking_alcohol",
        titleEn: "Smoking and alcohol honestly",
        titleAr: "التدخين والكحول بصراحة",
        summaryEn: "Both raise heart, bone and flash burden.",
        summaryAr: "كلاهما يرفع عبء القلب والعظم والهبات.",
        minutes: 3,
        isFree: false,
        sourceLabel: srcNhsHeartLabel,
        sourceUrl: srcNhsHeartUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الحقيقة", bodyEn: "Smoking harms arteries, bone, skin and healing, and can bring menopause earlier. Alcohol disturbs sleep, triggers sweats, and raises blood pressure and breast risk.", bodyAr: "التدخين يضر الشرايين والعظم والجلد والشفاء، وقد يقدم سن اليأس. الكحول يزعج النوم ويحفز العرق ويرفع ضغط الدم وخطر الثدي."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Set a quit date and use local stop-smoking support; willpower alone is the hardest route. For alcohol, plan alcohol-free days and smaller measures.", bodyAr: "حددي تاريخ إقلاع واستخدمي دعم الإقلاع المحلي؛ قوة الإرادة وحدها أصعب طريق. للكحول، خططي أياماً بلا كحول وكميات أصغر."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Track cigarettes or drinks beside sleep and flash scores for 2 weeks. Seeing your own link motivates more than warnings.", bodyAr: "سجّلي السجائر أو المشروبات بجانب درجات النوم والهبات لأسبوعين. رؤية رابطك أنت تحفز أكثر من التحذيرات."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Cutting down alcohol feels impossible, or withdrawal shakes appear. Ask for help openly; safe support exists. Also ask about stop-smoking medicines.", bodyAr: "بدا تقليل الكحول مستحيلاً، أو ظهرت رعشة انسحاب. اطلبي المساعدة بصراحة؛ دعم آمن موجود. واسألي عن أدوية الإقلاع عن التدخين أيضاً."),
        ],
      ),
      RichTopic(
        id: "ht_chest_pain",
        titleEn: "Chest pain: never guess",
        titleAr: "ألم الصدر: لا تخمّني أبداً",
        summaryEn: "Women heart symptoms can look different.",
        summaryAr: "أعراض قلب النساء قد تبدو مختلفة.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsHeartLabel,
        sourceUrl: srcNhsHeartUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Heart pain can feel like pressure, tightness, breathlessness, nausea, or pain in jaw, back or arm. It is not always crushing chest pain. Anxiety and reflux can mimic it.", bodyAr: "ألم القلب قد يبدو ضغطاً أو ضيقاً أو ضيق نفس أو غثياناً أو ألم فك أو ظهر أو ذراع. ليس دائماً ألم صدر ساحقاً. القلق والارتجاع قد يحاكيانه."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Know your risk numbers and keep them updated. Tell family where your health notes are. Planning is calm; guessing during pain is not.", bodyAr: "اعرفي أرقام خطرك وأبقيها محدثة. أخبري العائلة أين ملاحظاتك الصحية. التخطيط هدوء؛ التخمين أثناء الألم ليس كذلك."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note episodes of chest discomfort: time, activity, length, what helped. Bring the list to a clinician promptly, even if episodes passed.", bodyAr: "سجّلي نوبات انزعاج الصدر: الوقت والنشاط والطول وما ساعد. خذي القائمة للطبيب قريباً، حتى إن مرت النوبات."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Chest pressure lasts minutes, spreads, or comes with breathlessness, sweating or nausea. Call emergency services at once. Do not drive yourself.", bodyAr: "دام ضغط الصدر دقائق، أو انتشر، أو جاء مع ضيق نفس أو تعرق أو غثيان. اتصلي بالطوارئ فوراً. لا تقودي بنفسك."),
        ],
      ),
    ],
  ),
  RichCategory(
    id: "weight",
    titleEn: "Weight and metabolism",
    titleAr: "الوزن والتمثيل الغذائي",
    subtitleEn: "Waist, muscle, food rhythm, blood sugar",
    subtitleAr: "الخصر والعضلات وإيقاع الطعام وسكر الدم",
    colorValue: 0xFF7A6A2F,
    iconName: "monitor_weight",
    topics: [
      RichTopic(
        id: "wt_waist",
        titleEn: "Why weight moves to the waist",
        titleAr: "لماذا ينتقل الوزن للخصر",
        summaryEn: "Shape changes even at the same weight.",
        summaryAr: "الشكل يتغير حتى عند الوزن نفسه.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "As oestrogen falls, fat storage shifts toward the abdomen. Waist fat raises diabetes and heart risk more than hip fat. Age and muscle loss add to it.", bodyAr: "مع انخفاض الإستروجين، ينتقل تخزين الدهن نحو البطن. دهن الخصر يرفع خطر السكري والقلب أكثر من دهن الورك. العمر وفقد العضلات يضيفان إليه."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Focus on waist, strength and energy, not only scale weight. Regular movement, protein at meals, fibre and sleep all push back on waist gain.", bodyAr: "ركزي على الخصر والقوة والطاقة، لا وزن الميزان فقط. الحركة المنتظمة وبروتين الوجبات والألياف والنوم كلها تقاوم زيادة الخصر."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Measure waist monthly at the navel, relaxed, same time of day. Monthly trend beats daily weighing for shape change.", bodyAr: "قيسي الخصر شهرياً عند السرة، مسترخية، في الوقت نفسه من اليوم. اتجاه شهري أفضل من وزن يومي لتغير الشكل."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Weight rises fast without explanation, or waist grows with thirst, frequent urination or deep tiredness. Ask about diabetes and thyroid checks.", bodyAr: "ارتفع الوزن بسرعة دون تفسير، أو كبر الخصر مع عطش أو تبول متكرر أو تعب عميق. اسألي عن فحص السكري والغدة."),
        ],
      ),
      RichTopic(
        id: "wt_muscle",
        titleEn: "Muscle loss slows everything",
        titleAr: "فقد العضلات يبطئ كل شيء",
        summaryEn: "Less muscle, lower daily energy burn.",
        summaryAr: "عضلات أقل، حرق طاقة يومي أقل.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Muscle mass falls with age, faster without resistance exercise. Less muscle means fewer calories burned at rest and weaker bones and balance. It is reversible in part.", bodyAr: "كتلة العضلات تنخفض مع العمر، أسرع دون تمارين مقاومة. عضلات أقل تعني سعرات أقل محروقة وقت الراحة وعظاماً وتوازناً أضعف. وهي قابلة للعكس جزئياً."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Do resistance exercise 2 to 3 times weekly: bands, weights, body weight. Eat protein at each meal. Muscle is built by load plus food plus sleep.", bodyAr: "مارسي تمارين مقاومة 2 إلى 3 مرات أسبوعياً: أشرطة أو أوزان أو وزن الجسم. كلي بروتيناً في كل وجبة. العضلات تُبنى بالحمل والطعام والنوم."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note strength sessions and one test monthly, such as sit-to-stands in 30 seconds. Strength rising is progress even if weight is flat.", bodyAr: "سجّلي جلسات القوة واختباراً شهرياً، كالقيام من الكرسي في 30 ثانية. صعود القوة تقدم حتى إن ثبت الوزن."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Weakness is new, one-sided, or stops daily tasks like stairs and jars. Ask about causes beyond ageing, including thyroid and anaemia.", bodyAr: "كان الضعف جديداً أو في جهة واحدة أو أوقف مهام يومية كالدرج وفتح العلب. اسألي عن أسباب غير التقدم بالعمر، منها الغدة وفقر الدم."),
        ],
      ),
      RichTopic(
        id: "wt_meals",
        titleEn: "Meals that keep you full",
        titleAr: "وجبات تبقيك شبعانة",
        summaryEn: "Protein, fibre, volume, rhythm.",
        summaryAr: "بروتين وألياف وحجم وإيقاع.",
        minutes: 3,
        isFree: false,
        sourceLabel: srcNhsDiabetesLabel,
        sourceUrl: srcNhsDiabetesUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Hunger hormones and blood sugar swings drive snacking, especially after poor sleep. Meals with protein, fibre and volume keep fullness longer. Skipping meals often backfires at night.", bodyAr: "هرمونات الجوع وتقلب سكر الدم يدفعان للوجبات الخفيفة، خصوصاً بعد سوء النوم. وجبات ببروتين وألياف وحجم تبقي الشبع أطول. تخطي الوجبات غالباً يرتد ليلاً."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Build plates: palm of protein, fist of vegetables or salad, smart carbs, healthy fats. Eat slowly enough to notice fullness. Keep evening snacks planned, not forbidden.", bodyAr: "ابني الأطباق: كف بروتين وقبضة خضار أو سلطة وكربوهيدرات ذكية ودهون صحية. كلي ببطء يكفي لملاحظة الشبع. اجعلي وجبات المساء الخفيفة مخططة، لا ممنوعة."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "For 3 days note meals, snacks and hunger before eating. Patterns around sleep and stress usually appear fast.", bodyAr: "لثلاثة أيام سجّلي الوجبات والخفيفات والجوع قبل الأكل. أنماط حول النوم والتوتر عادة تظهر بسرعة."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Eating feels out of control, or weight and mood distress you greatly. Ask about structured weight support and checking blood sugar.", bodyAr: "بدا الأكل خارج السيطرة، أو أزعجك الوزن والمزاج كثيراً. اسألي عن دعم وزن منظم وفحص سكر الدم."),
        ],
      ),
      RichTopic(
        id: "wt_strength_plan",
        titleEn: "A starter strength week",
        titleAr: "أسبوع قوة للمبتدئة",
        summaryEn: "Two sessions, whole body, no gym needed.",
        summaryAr: "جلستان وجسم كامل وبلا نادٍ.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Beginners gain strength fast with simple movements done well. Two full-body sessions weekly beat daily exhausting workouts. Recovery days are when muscle actually builds.", bodyAr: "المبتدئة تكسب قوة بسرعة بحركات بسيطة منفذة جيداً. جلستان لكامل الجسم أسبوعياً أفضل من تمارين مرهقة يومية. أيام الراحة حين تُبنى العضلات فعلاً."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Session: sit-to-stand, wall press-ups, band rows, heel raises, step-ups. One or 2 rounds, slow and controlled. Stop a set when form breaks.", bodyAr: "الجلسة: قيام من كرسي ودفع حائط وسحب شريط ورفع كعبين وصعود درجة. جولة أو جولتان، ببطء وتحكم. أوقفي المجموعة حين يختل الشكل."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Write reps per exercise each session. Add 1 rep or slight resistance when it feels easy. Small additions compound over months.", bodyAr: "اكتبي التكرارات لكل تمرين كل جلسة. أضيفي تكراراً أو مقاومة خفيفة حين يبدو سهلاً. إضافات صغيرة تتراكم عبر أشهر."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Pain is sharp, in a joint, or lasts days after training. Muscle effort is fine; joint pain is a signal to adjust and ask.", bodyAr: "كان الألم حاداً أو في مفصل أو دام أياماً بعد التدريب. جهد العضلات مقبول؛ ألم المفصل إشارة للتعديل والسؤال."),
        ],
      ),
      RichTopic(
        id: "wt_sleep_eating",
        titleEn: "Sleep, stress and eating",
        titleAr: "النوم والتوتر والأكل",
        summaryEn: "Tired brains crave quick energy.",
        summaryAr: "أدمغة متعبة تشتهي طاقة سريعة.",
        minutes: 2,
        isFree: false,
        sourceLabel: srcNhsDiabetesLabel,
        sourceUrl: srcNhsDiabetesUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الرابط", bodyEn: "Poor sleep raises hunger and cravings the next day. Stress eating is often evening eating. Willpower is weakest exactly when sleep is worst.", bodyAr: "سوء النوم يرفع الجوع والاشتهاء في اليوم التالي. أكل التوتر غالباً أكل مسائي. قوة الإرادة أضعف بالضبط حين يكون النوم أسوأ."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "After a bad night, plan protein-rich meals and a walk, and keep trigger foods out of easy reach. Sleep repair is weight work too.", bodyAr: "بعد ليلة سيئة، خططي وجبات غنية بالبروتين ومشياً، وأبعدي أطعمة الإغراء عن المتناول السهل. إصلاح النوم عمل وزن أيضاً."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note sleep score beside evening snacking for 2 weeks. Many women see the link in their own handwriting and stop blaming character.", bodyAr: "سجّلي درجة النوم بجانب أكل المساء الخفيف لأسبوعين. كثيرات يرين الرابط بخطهن ويتوقفن عن لوم الشخصية."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Night eating, bingeing or shame around food dominates evenings. Ask for support; eating patterns respond to help, not secrecy.", bodyAr: "سيطر أكل الليل أو النهم أو الخجل حول الطعام على الأمسيات. اطلبي الدعم؛ أنماط الأكل تستجيب للمساعدة، لا للسرية."),
        ],
      ),
      RichTopic(
        id: "wt_diabetes",
        titleEn: "Blood sugar and diabetes risk",
        titleAr: "سكر الدم وخطر السكري",
        summaryEn: "Risk rises quietly; checks catch it.",
        summaryAr: "الخطر يرتفع بهدوء؛ الفحوص تلتقطه.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsDiabetesLabel,
        sourceUrl: srcNhsDiabetesUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Type 2 diabetes risk rises with age, waist gain and family history. Early stages often have no symptoms. Blood tests find risk before damage.", bodyAr: "خطر السكري من النوع 2 يرتفع مع العمر وزيادة الخصر وتاريخ العائلة. المراحل المبكرة غالباً بلا أعراض. تحاليل الدم تجد الخطر قبل الضرر."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Walk after meals, choose fibre-rich carbs, limit sugary drinks, and build muscle. Small daily habits lower risk more than short strict diets.", bodyAr: "امشي بعد الوجبات، اختاري كربوهيدرات غنية بالألياف، قللي المشروبات السكرية، وابني عضلات. عادات يومية صغيرة تخفض الخطر أكثر من حميات قصيرة صارمة."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Keep blood sugar test dates and results with waist measures. Ask what your result means and when to recheck.", bodyAr: "احتفظي بتواريخ فحص سكر الدم ونتائجه مع قياسات الخصر. اسألي ماذا تعني نتيجتك ومتى تعيدين الفحص."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "You notice great thirst, frequent urination, blurred vision, slow-healing cuts, or repeated thrush. Ask for a diabetes check promptly.", bodyAr: "لاحظت عطشاً كبيراً أو تبولاً متكرراً أو نظراً ضبابياً أو جروحاً بطيئة الشفاء أو فطريات متكررة. اطلبي فحص سكري قريباً."),
        ],
      ),
    ],
  ),
  RichCategory(
    id: "skin_hair",
    titleEn: "Skin, hair and nails",
    titleAr: "الجلد والشعر والأظافر",
    subtitleEn: "Dryness, sensitivity, thinning, sun care",
    subtitleAr: "جفاف وحساسية وترقق وعناية بالشمس",
    colorValue: 0xFFB07A4A,
    iconName: "spa",
    topics: [
      RichTopic(
        id: "sk_dry",
        titleEn: "Drier, thinner skin",
        titleAr: "جلد أجف وأرق",
        summaryEn: "Collagen falls; gentle care helps.",
        summaryAr: "الكولاجين ينخفض؛ عناية لطيفة تساعد.",
        minutes: 2,
        isFree: true,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Skin loses collagen and oil around menopause, becoming drier and less elastic. Wrinkles deepen and skin bruises more easily. Sun history shows more now.", bodyAr: "يفقد الجلد الكولاجين والزيت حول سن اليأس، فيصبح أجف وأقل مرونة. التجاعيد تعمق والجلد يتكدم أسهل. تاريخ الشمس يظهر أكثر الآن."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Moisturise after bathing while skin is damp. Use gentle cleansers and lukewarm water. Protect skin from sun daily; it is the strongest anti-ageing step.", bodyAr: "رطّبي بعد الاستحمام والجلد رطب. استخدمي منظفات لطيفة وماء فاتراً. احمي الجلد من الشمس يومياً؛ إنها أقوى خطوة ضد الشيخوخة."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note dryness and itching scores weekly beside new products. One change at a time shows what truly helps your skin.", bodyAr: "سجّلي درجات الجفاف والحكة أسبوعياً بجانب منتجات جديدة. تغيير واحد كل مرة يظهر ما يساعد جلدك فعلاً."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Skin cracks, bleeds, weeps, or itching ruins sleep. Also ask about any sore that does not heal within weeks.", bodyAr: "تشقق الجلد أو نزف أو نضّ، أو أفسدت الحكة النوم. واسألي عن أي قرحة لا تشفى خلال أسابيع."),
        ],
      ),
      RichTopic(
        id: "sk_itch",
        titleEn: "Itching and sensitivity",
        titleAr: "الحكة والحساسية",
        summaryEn: "Crawling, burning, reactive skin.",
        summaryAr: "جلد يزحف ويحرق ويتفاعل.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Dry skin, heat and hormone shifts can cause itching, tingling or a crawling feeling. Scratching breaks thin skin and invites infection. Other causes exist too.", bodyAr: "جفاف الجلد والحرارة وتغير الهرمونات قد تسبب حكة أو وخزاً أو شعور زحف. الحك يكسر الجلد الرقيق ويدعو الالتهاب. أسباب أخرى موجودة أيضاً."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Moisturise generously, wear soft breathable layers, and keep nails short. Cool compresses calm itch without breaking skin. Avoid strongly perfumed products for a while.", bodyAr: "رطّبي بسخاء، ارتدي طبقات ناعمة تتنفس، وأبقي الأظافر قصيرة. كمادات باردة تهدئ الحكة دون كسر الجلد. تجنبي منتجات قوية العطر لفترة."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note itch time, place on body, heat, new soaps and medicines. Itch with no rash and itch with rash point different ways.", bodyAr: "سجّلي وقت الحكة ومكانها في الجسم والحرارة وصابوناً وأدوية جديدة. حكة بلا طفح وحكة مع طفح تشيران لاتجاهين مختلفين."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Itching is widespread, comes with yellowing eyes, dark urine, weight loss, or a new rash with blisters. Those need medical checking.", bodyAr: "كانت الحكة واسعة، أو جاءت مع اصفرار عينين أو بول داكن أو فقد وزن أو طفح جديد ببثور. هذه تحتاج فحصاً طبياً."),
        ],
      ),
      RichTopic(
        id: "sk_hair_thin",
        titleEn: "Hair thinning and shedding",
        titleAr: "ترقق الشعر وتساقطه",
        summaryEn: "Parting widens; shedding phases pass.",
        summaryAr: "الفرق يتسع؛ مراحل التساقط تمر.",
        minutes: 3,
        isFree: false,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Hair often thins at the parting and temples as hormones shift. Heavy shedding can follow illness, stress or low iron. New facial hair can appear at the same time.", bodyAr: "يرق الشعر غالباً عند الفرق والصدغين مع تغير الهرمونات. تساقط غزير قد يتبع مرضاً أو توتراً أو نقص حديد. شعر وجه جديد قد يظهر في الوقت نفسه."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Handle hair gently: less heat, fewer tight styles, mild washing. Eat enough protein and iron-rich foods. Photograph the parting monthly in same light to judge change.", bodyAr: "عاملي الشعر بلطف: حرارة أقل وتسريحات مشدودة أقل وغسل خفيف. كلي بروتيناً كافياً وأطعمة غنية بالحديد. صوّري الفرق شهرياً في الضوء نفسه للحكم على التغير."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note shedding phases with illness, stress, diet change and period heaviness. Hair answers events from months earlier, so timelines matter.", bodyAr: "سجّلي مراحل التساقط مع المرض والتوتر وتغير الغذاء وغزارة الدورة. الشعر يجيب أحداثاً من أشهر سابقة، فالخطوط الزمنية تهم."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Hair loss is patchy, rapid, with scalp pain, scaling or scarring. Also ask if shedding comes with tiredness or heavy periods.", bodyAr: "كان فقد الشعر بقعياً أو سريعاً مع ألم فروة أو قشور أو ندوب. واسألي إن جاء التساقط مع تعب أو دورات غزيرة."),
        ],
      ),
      RichTopic(
        id: "sk_nails",
        titleEn: "Brittle nails and ridges",
        titleAr: "أظافر هشة وخطوط",
        summaryEn: "Slow growth tells a longer story.",
        summaryAr: "نمو بطيء يروي قصة أطول.",
        minutes: 2,
        isFree: true,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Nails may grow slower, split, or show vertical ridges with age. Water, detergents and nail products add damage. Ridges alone are usually harmless.", bodyAr: "قد تنمو الأظافر أبطأ أو تنقسم أو تظهر خطوطاً عمودية مع العمر. الماء والمنظفات ومنتجات الأظافر تضيف ضرراً. الخطوط وحدها عادة غير مؤذية."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Wear gloves for washing and cleaning. Moisturise hands and cuticles. Keep nails shorter while they recover; file in one direction gently.", bodyAr: "ارتدي قفازات للغسل والتنظيف. رطّبي اليدين والجلد حول الأظافر. أبقي الأظافر أقصر أثناء تعافيها؛ ابردي باتجاه واحد بلطف."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note nail changes beside diet, thyroid symptoms and new medicines. Photograph monthly; nails change slowly and memory exaggerates.", bodyAr: "سجّلي تغيرات الأظافر بجانب الغذاء وأعراض الغدة وأدوية جديدة. صوّري شهرياً؛ الأظافر تتغير ببطء والذاكرة تبالغ."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "One nail changes colour, lifts, bleeds, or a dark line appears under a nail. Single-nail change deserves in-person checking.", bodyAr: "تغير لون ظفر واحد أو ارتفع أو نزف أو ظهر خط داكن تحت ظفر. تغير ظفر واحد يستحق فحصاً شخصياً."),
        ],
      ),
      RichTopic(
        id: "sk_sun",
        titleEn: "Sun protection that sticks",
        titleAr: "حماية شمس تثبت",
        summaryEn: "Daily habit, not beach-only.",
        summaryAr: "عادة يومية، لا للشاطئ فقط.",
        minutes: 2,
        isFree: false,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Sun damage accumulates and shows as spots, wrinkles and skin cancer risk. Thinner menopausal skin burns and marks more easily. Shade, clothing and sunscreen work together.", bodyAr: "ضرر الشمس يتراكم ويظهر بقعاً وتجاعيد وخطر سرطان جلد. جلد سن اليأس الأرق يحترق ويترك علامات أسهل. الظل والملابس وواقي الشمس تعمل معاً."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Put sunscreen beside your toothbrush for morning use on face, neck and hands. Wear a hat for walks. Reapply outdoors as the label directs.", bodyAr: "ضعي واقي الشمس بجانب فرشاة أسنانك لاستخدام صباحي على الوجه والرقبة واليدين. ارتدي قبعة للمشي. أعيدي وضعه خارجاً كما يوجه الملصق."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note new or changing moles with date and photo beside a coin for size. Change over weeks is the key fact.", bodyAr: "سجّلي شامات جديدة أو متغيرة بتاريخ وصورة بجانب عملة للحجم. التغير عبر أسابيع هو الحقيقة الأساسية."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "A mole grows, changes shape or colour, itches, crusts or bleeds. Ask promptly; early skin checks save trouble later.", bodyAr: "كبرت شامة أو تغير شكلها أو لونها أو حكّت أو تقشرت أو نزفت. اسألي قريباً؛ فحوص الجلد المبكرة توفر متاعب لاحقاً."),
        ],
      ),
      RichTopic(
        id: "sk_acne_rosacea",
        titleEn: "Spots and flushing skin",
        titleAr: "بثور وجلد محمر",
        summaryEn: "Adult acne and rosacea can flare now.",
        summaryAr: "حب شباب البالغين والوردية قد يشتعلان الآن.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Hormone shifts can bring jawline spots or rosacea flushing. Heat, alcohol, spicy food and harsh products can flare rosacea. Flashes and skin flushing can feed each other.", bodyAr: "تغير الهرمونات قد يجلب بثور خط الفك أو احمرار وردية. الحرارة والكحول والطعام الحار ومنتجات قاسية قد تشعل الوردية. الهبات واحمرار الجلد قد يغذيان بعضهما."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Simplify skincare: gentle cleanser, moisturiser, sunscreen. Introduce one product at a time. Note your personal flare triggers before buying more products.", bodyAr: "بسّطي عناية الجلد: منظف لطيف ومرطب وواقي شمس. أدخلي منتجاً واحداً كل مرة. سجّلي محفزات اشتعالك الشخصية قبل شراء منتجات أكثر."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Score flushing beside flash count, alcohol and new products. Skin diaries stop expensive guessing.", bodyAr: "قيّمي الاحمرار بجانب عدد الهبات والكحول ومنتجات جديدة. مذكرات الجلد توقف تخميناً مكلفاً."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Spots scar, eyes feel gritty with flushing, or skin pain and swelling appear. Ask about skin treatment options rather than layering cosmetics.", bodyAr: "تركت البثور ندوباً، أو شعرت العينان برمل مع الاحمرار، أو ظهر ألم وتورم جلد. اسألي عن خيارات علاج الجلد بدل تكديس مستحضرات."),
        ],
      ),
    ],
  ),
  RichCategory(
    id: "intimacy_bladder",
    titleEn: "Intimacy and bladder",
    titleAr: "العلاقة والمثانة",
    subtitleEn: "Dryness, desire, pain, urgency and leaks",
    subtitleAr: "جفاف ورغبة وألم وإلحاح وتسرب",
    colorValue: 0xFF8A4A7A,
    iconName: "water_drop",
    topics: [
      RichTopic(
        id: "ib_dryness",
        titleEn: "Vaginal dryness is treatable",
        titleAr: "جفاف المهبل قابل للعلاج",
        summaryEn: "Common, progressive, and not to endure silently.",
        summaryAr: "شائع ومتقدم، ولا يُتحمل بصمت.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNiceLabel,
        sourceUrl: srcNiceUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Lower oestrogen thins vaginal tissue, causing dryness, soreness, burning and sometimes urinary symptoms. Unlike flashes, this usually worsens without treatment over time.", bodyAr: "انخفاض الإستروجين يرقق نسيج المهبل، مسبباً جفافاً وألماً وحرقاً وأحياناً أعراض بول. بخلاف الهبات، هذا عادة يسوء دون علاج عبر الوقت."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Vaginal moisturisers and lubricants can ease dryness and friction. Guidance also describes local vaginal oestrogen as an option to discuss with a clinician.", bodyAr: "مرطبات ومزلقات مهبلية قد تخفف الجفاف والاحتكاك. تصف الإرشادات أيضاً الإستروجين المهبلي الموضعي خياراً للنقاش مع الطبيب."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Score dryness, soreness and urinary urgency weekly. Note what helps and for how long. Progress here is often steady and measurable.", bodyAr: "قيّمي الجفاف والألم وإلحاح البول أسبوعياً. سجّلي ما يساعد ولأي مدة. التقدم هنا غالباً ثابت وقابل للقياس."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "There is bleeding, discharge with odour, sores, or pain that persists. Ask about local treatment options even if you use or avoid systemic HRT.", bodyAr: "وجد نزيف أو إفراز برائحة أو قرح أو ألم مستمر. اسألي عن خيارات العلاج الموضعي حتى إن استخدمت الهرمونات الجهازية أو تجنبتها."),
        ],
      ),
      RichTopic(
        id: "ib_desire",
        titleEn: "Desire changes, honestly",
        titleAr: "تغير الرغبة، بصراحة",
        summaryEn: "Body, sleep, mood and relationship all speak.",
        summaryAr: "الجسم والنوم والمزاج والعلاقة كلها تتكلم.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Desire may fall with poor sleep, pain, low mood, stress or body changes. For some women desire rises as pregnancy worry ends. Both patterns are normal.", bodyAr: "قد تنخفض الرغبة مع سوء النوم والألم والمزاج المنخفض والتوتر أو تغير الجسم. لبعض النساء ترتفع الرغبة مع انتهاء قلق الحمل. كلا النمطين طبيعي."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Treat pain and dryness first; desire rarely survives pain. Talk plainly with your partner about what feels good now. Closeness without pressure rebuilds wanting.", bodyAr: "عالجي الألم والجفاف أولاً؛ الرغبة نادراً تنجو من الألم. تحدثي بوضوح مع شريكك عما يبدو جيداً الآن. قرب بلا ضغط يعيد بناء الرغبة."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note desire beside sleep, mood and pain scores. If pain predicts low desire, pain is the first topic, not desire itself.", bodyAr: "سجّلي الرغبة بجانب درجات النوم والمزاج والألم. إن تنبأ الألم برغبة منخفضة، فالألم الموضوع الأول، لا الرغبة نفسها."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Loss of desire distresses you or your relationship. Ask about mood, medicines, pain and hormone options in one honest conversation.", bodyAr: "أزعجك فقد الرغبة أو أزعج علاقتك. اسألي عن المزاج والأدوية والألم وخيارات الهرمونات في حديث صادق واحد."),
        ],
      ),
      RichTopic(
        id: "ib_pain_sex",
        titleEn: "Pain during intimacy",
        titleAr: "ألم أثناء العلاقة",
        summaryEn: "Pain is information, not a duty.",
        summaryAr: "الألم معلومة، لا واجب.",
        minutes: 3,
        isFree: false,
        sourceLabel: srcNiceLabel,
        sourceUrl: srcNiceUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Dryness, thinning tissue, pelvic floor tension, infection or skin conditions can all cause pain. Deep pelvic pain has other causes too. Location and timing guide checking.", bodyAr: "الجفاف وترقق النسيج وتوتر قاع الحوض والالتهاب وحالات جلد كلها قد تسبب ألماً. ألم الحوض العميق له أسباب أخرى أيضاً. المكان والتوقيت يوجهان الفحص."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Use lubricant generously, go slowly, and stop if pain sharpens. Treating dryness often helps within weeks. Never push through tearing pain.", bodyAr: "استخدمي مزلقاً بسخاء، تقدما ببطء، وتوقفا إن اشتد الألم. علاج الجفاف غالباً يساعد خلال أسابيع. لا تدفعي أبداً عبر ألم ممزق."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note pain place: entrance or deep, during or after, with bleeding or discharge. These details help a clinician choose examination and treatment.", bodyAr: "سجّلي مكان الألم: مدخل أم عميق، أثناء أم بعد، مع نزيف أو إفراز. هذه التفاصيل تساعد الطبيب على اختيار الفحص والعلاج."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Pain persists, bleeding follows intimacy, or deep pain is new. Ask for examination; enduring pain is not required and rarely fixes itself.", bodyAr: "استمر الألم، أو تبع النزيف العلاقة، أو كان الألم العميق جديداً. اطلبي فحصاً؛ تحمل الألم غير مطلوب ونادراً يصلح نفسه."),
        ],
      ),
      RichTopic(
        id: "ib_urgency",
        titleEn: "Urgency, frequency and leaks",
        titleAr: "إلحاح وتكرار وتسرب",
        summaryEn: "Bladder symptoms are common and helpable.",
        summaryAr: "أعراض المثانة شائعة وقابلة للمساعدة.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsBladderLabel,
        sourceUrl: srcNhsBladderUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Urgency, going often, night trips and leaks increase around menopause. Caffeine, constipation and pelvic floor weakness add to it. Infection must be ruled out when symptoms change.", bodyAr: "الإلحاح والذهاب المتكرر وزيارات الليل والتسرب تزيد حول سن اليأس. الكافيين والإمساك وضعف قاع الحوض تضيف إليها. الالتهاب يجب نفيه حين تتغير الأعراض."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Cut caffeine for 2 weeks and watch urgency. Treat constipation with fibre, fluids and movement. Pelvic floor exercises help many women when done correctly and daily.", bodyAr: "قللي الكافيين لأسبوعين وراقبي الإلحاح. عالجي الإمساك بالألياف والسوائل والحركة. تمارين قاع الحوض تساعد كثيرات حين تُفعل صحيحة ويومياً."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "For 3 days note drinks, toilet trips, leaks and urgency strength. A bladder diary is the first tool clinicians use.", bodyAr: "لثلاثة أيام سجّلي المشروبات وزيارات الحمام والتسرب وقوة الإلحاح. مذكرة المثانة أول أداة يستخدمها الأطباء."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "There is blood in urine, burning with fever, inability to pass urine, or leaks that shrink your life. Ask about bladder training and treatment options.", bodyAr: "وجد دم في البول، أو حرق مع حمى، أو عجز عن التبول، أو تسرب يضيّق حياتك. اسألي عن تدريب المثانة وخيارات العلاج."),
        ],
      ),
      RichTopic(
        id: "ib_pelvic_floor",
        titleEn: "Pelvic floor, simply",
        titleAr: "قاع الحوض، ببساطة",
        summaryEn: "Small muscles, daily practice, real effect.",
        summaryAr: "عضلات صغيرة وممارسة يومية وأثر حقيقي.",
        minutes: 3,
        isFree: false,
        sourceLabel: srcNhsBladderLabel,
        sourceUrl: srcNhsBladderUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما هو", bodyEn: "The pelvic floor supports bladder, womb and bowel. Childbirth, ageing and hormone change can weaken it. Training it improves leaks for many women.", bodyAr: "قاع الحوض يدعم المثانة والرحم والأمعاء. الولادة والتقدم بالعمر وتغير الهرمونات قد تضعفه. تدريبه يحسن التسرب لكثيرات."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Squeeze as if stopping urine and wind, hold a few seconds, relax fully. Repeat in sets daily, breathing normally. Attach sets to toothbrushing or kettle boiling.", bodyAr: "اقبضي كأنك توقفين البول والريح، امسكي ثوانٍ قليلة، استرخي تماماً. كرري في مجموعات يومياً وتنفسي طبيعياً. اربطي المجموعات بتنظيف الأسنان أو غلي الماء."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Tick daily sets and leak episodes weekly. Judge after 8 to 12 weeks, not after 3 days. Muscle training is slow and then suddenly noticeable.", bodyAr: "علّمي المجموعات اليومية ونوبات التسرب أسبوعياً. احكمي بعد 8 إلى 12 أسبوعاً، لا بعد 3 أيام. تدريب العضلات بطيء ثم ملحوظ فجأة."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "You feel a bulge or heaviness in the vagina, cannot feel the squeeze, or pain occurs. Ask for pelvic floor physiotherapy assessment.", bodyAr: "شعرت بانتفاخ أو ثقل في المهبل، أو لم تشعري بالقبض، أو حدث ألم. اطلبي تقييم علاج طبيعي لقاع الحوض."),
        ],
      ),
      RichTopic(
        id: "ib_uti",
        titleEn: "Urine infections and warning signs",
        titleAr: "التهابات البول وعلامات التحذير",
        summaryEn: "Burning is not always infection; fever matters.",
        summaryAr: "الحرق ليس دائماً التهاباً؛ الحمى تهم.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsBladderLabel,
        sourceUrl: srcNhsBladderUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Urine infections become more common after menopause. Burning and urgency can also come from dryness without infection. Testing urine helps tell them apart.", bodyAr: "التهابات البول تصبح أشيع بعد سن اليأس. الحرق والإلحاح قد يأتيان أيضاً من الجفاف دون التهاب. فحص البول يساعد على التفريق بينهما."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Drink enough fluids, do not hold urine for hours, and treat vaginal dryness. Note repeated infections with dates for your clinician.", bodyAr: "اشربي سوائل كافية، لا تحبسي البول ساعات، وعالجي جفاف المهبل. سجّلي الالتهابات المتكررة بتواريخ لطبيبك."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Track burning, urgency, fever, back pain and urine colour together. Fever and back pain change urgency of care.", bodyAr: "سجّلي الحرق والإلحاح والحمى وألم الظهر ولون البول معاً. الحمى وألم الظهر يغيران إلحاح الرعاية."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Burning comes with fever, back or side pain, vomiting, blood in urine, or confusion. Seek same-day medical help for those signs.", bodyAr: "جاء الحرق مع حمى أو ألم ظهر أو جانب أو قيء أو دم في البول أو تشوش. اطلبي مساعدة طبية في اليوم نفسه لتلك العلامات."),
        ],
      ),
    ],
  ),
  RichCategory(
    id: "joints",
    titleEn: "Joints and muscles",
    titleAr: "المفاصل والعضلات",
    subtitleEn: "Stiffness, aches, pacing and posture",
    subtitleAr: "تيبس وأوجاع وتنظيم جهد ووضعية",
    colorValue: 0xFF4A7A5B,
    iconName: "directions_walk",
    topics: [
      RichTopic(
        id: "jt_stiffness",
        titleEn: "Morning stiffness",
        titleAr: "تيبس الصباح",
        summaryEn: "Minutes matter: short or long stiffness.",
        summaryAr: "الدقائق تهم: تيبس قصير أم طويل.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsJointsLabel,
        sourceUrl: srcNhsJointsUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Joints often feel stiff on waking in these years. Stiffness easing within about 30 minutes differs from stiffness lasting over an hour. Duration is a clue clinicians use.", bodyAr: "المفاصل غالباً تتيبس عند الاستيقاظ في هذه السنوات. تيبس يخف خلال نحو 30 دقيقة يختلف عن تيبس يدوم أكثر من ساعة. المدة دليل يستخدمه الأطباء."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Move gently before demanding tasks: warm shower, finger and ankle circles, short walk. Keep hands warm in cold weather. Motion lubricates joints.", bodyAr: "تحركي بلطف قبل مهام متطلبة: دش دافئ ودوائر أصابع وكاحل ومشي قصير. أبقي اليدين دافئتين في البرد. الحركة تزيّت المفاصل."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Time morning stiffness in minutes for 2 weeks. Note swollen joints by name. Minutes plus swelling is strong information.", bodyAr: "وقّتي تيبس الصباح بالدقائق لأسبوعين. سجّلي المفاصل المتورمة بالاسم. الدقائق مع التورم معلومة قوية."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Stiffness lasts over an hour most mornings, joints swell, or grip weakens. Inflammatory arthritis needs early treatment; do not wait months.", bodyAr: "دام التيبس أكثر من ساعة معظم الصباحات، أو تورمت المفاصل، أو ضعفت القبضة. التهاب المفاصل الالتهابي يحتاج علاجاً مبكراً؛ لا تنتظري أشهراً."),
        ],
      ),
      RichTopic(
        id: "jt_knees_hands",
        titleEn: "Knees, hands and feet",
        titleAr: "الركب واليدان والقدمان",
        summaryEn: "Load, shoes and grip all count.",
        summaryAr: "الحمل والأحذية والقبضة كلها تُحسب.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsJointsLabel,
        sourceUrl: srcNhsJointsUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Knee, hand and foot pain often rise with age, weight load and hormone change. Osteoarthritis is common and movement usually helps more than rest alone.", bodyAr: "ألم الركبة واليد والقدم غالباً يرتفع مع العمر وحمل الوزن وتغير الهرمونات. خشونة المفاصل شائعة والحركة عادة تساعد أكثر من الراحة وحدها."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Strengthen thigh and hip muscles for knees. Use cushioned supportive shoes. For hands, warm water, larger grips and pacing jar-opening tasks help.", bodyAr: "قوّي عضلات الفخذ والورك للركب. استخدمي أحذية مبطنة داعمة. لليدين، ماء دافئ ومسكات أكبر وتنظيم مهام فتح العلب يساعد."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Score pain by joint weekly beside activity. Find the activity dose that helps without next-day flare. That dose is your training zone.", bodyAr: "قيّمي الألم لكل مفصل أسبوعياً بجانب النشاط. جدي جرعة النشاط التي تساعد دون اشتعال اليوم التالي. تلك الجرعة منطقة تدريبك."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "A joint locks, gives way, swells repeatedly, or pain stops walking. Also ask after injury with inability to bear weight.", bodyAr: "انقفل مفصل أو خانك أو تورم تكراراً أو أوقف الألم المشي. واسألي بعد إصابة مع عجز عن تحمل الوزن."),
        ],
      ),
      RichTopic(
        id: "jt_pacing",
        titleEn: "Pacing: boom and bust ends",
        titleAr: "تنظيم الجهد: نهاية الاندفاع والانهيار",
        summaryEn: "Steady days beat heroic days.",
        summaryAr: "أيام ثابتة أفضل من أيام بطولية.",
        minutes: 2,
        isFree: false,
        sourceLabel: srcNhsJointsLabel,
        sourceUrl: srcNhsJointsUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Doing everything on a good day often buys 2 bad days after. Pacing spreads effort so total weekly activity rises. It is strategy, not giving up.", bodyAr: "فعل كل شيء في يوم جيد غالباً يشتري يومين سيئين بعده. تنظيم الجهد يوزع الجهد فيرتفع نشاط الأسبوع الكلي. إنها استراتيجية، لا استسلام."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Split big jobs into timed parts with rests before pain spikes. Alternate heavy and light tasks. Stop while you still feel able to do a little more.", bodyAr: "قسّمي الأعمال الكبيرة لأجزاء موقوتة مع راحات قبل ذروة الألم. بدّلي مهام ثقيلة وخفيفة. توقفي وأنت ما زلت قادرة على قليل إضافي."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note activity and next-day pain for 2 weeks. Your personal limit becomes visible and adjustable, not mysterious.", bodyAr: "سجّلي النشاط وألم اليوم التالي لأسبوعين. حدك الشخصي يصبح مرئياً وقابلاً للتعديل، لا غامضاً."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Pain steadily worsens despite pacing and strengthening, or night pain dominates. Ask about physiotherapy and pain options.", bodyAr: "ساء الألم بثبات رغم التنظيم والتقوية، أو سيطر ألم الليل. اسألي عن العلاج الطبيعي وخيارات الألم."),
        ],
      ),
      RichTopic(
        id: "jt_heat_cold",
        titleEn: "Heat, cold and comfort",
        titleAr: "حرارة وبرودة وراحة",
        summaryEn: "Simple tools, used safely.",
        summaryAr: "أدوات بسيطة، مستخدمة بأمان.",
        minutes: 2,
        isFree: true,
        sourceLabel: srcNhsJointsLabel,
        sourceUrl: srcNhsJointsUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Heat eases stiffness and muscle ache for many women. Cold can calm a hot swollen joint after activity. Comfort tools support movement; they do not replace it.", bodyAr: "الحرارة تخفف التيبس وألم العضلات لكثيرات. البرودة قد تهدئ مفصلاً حاراً متورماً بعد نشاط. أدوات الراحة تدعم الحركة؛ لا تحل محلها."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Use a warm pack or shower for stiff mornings. Use a cold pack with a cloth barrier for a swollen joint, short periods. Check skin often.", bodyAr: "استخدمي كمادة دافئة أو دشاً لصباحات التيبس. استخدمي كمادة باردة بحاجز قماش لمفصل متورم، لفترات قصيرة. افحصي الجلد كثيراً."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note which tool helps which joint. Personal response varies; your notes stop trial-and-error each flare.", bodyAr: "سجّلي أي أداة تساعد أي مفصل. الاستجابة الشخصية تختلف؛ ملاحظاتك توقف التجربة والخطأ كل اشتعال."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "A joint is hot, red, very swollen, or you cannot move it, especially with fever. That needs same-day medical assessment.", bodyAr: "كان مفصل حاراً أو أحمر أو متورماً جداً أو لم تستطيعي تحريكه، خصوصاً مع حمى. هذا يحتاج تقييماً طبياً في اليوم نفسه."),
        ],
      ),
      RichTopic(
        id: "jt_posture_desk",
        titleEn: "Desk, neck and shoulders",
        titleAr: "المكتب والرقبة والكتفان",
        summaryEn: "Setup plus movement breaks.",
        summaryAr: "تجهيز مع فواصل حركة.",
        minutes: 2,
        isFree: false,
        sourceLabel: srcNhsJointsLabel,
        sourceUrl: srcNhsJointsUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما المشكلة", bodyEn: "Long sitting stiffens neck, shoulders, hips and back. Menopause aches amplify poor setup. The best posture is the next posture: change often.", bodyAr: "الجلوس الطويل يتيبس الرقبة والكتفين والوركين والظهر. أوجاع سن اليأس تضخم التجهيز السيئ. أفضل وضعية هي الوضعية التالية: غيّري كثيراً."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Screen at eye level, feet supported, elbows relaxed. Stand or walk briefly every 30 minutes. Shoulder rolls and chest opening stretches reset tension.", bodyAr: "شاشة بمستوى العين وقدمان مدعومتان ومرفقان مسترخيان. قفي أو امشي قليلاً كل 30 دقيقة. دوائر الكتف وتمدد فتح الصدر يعيدان ضبط التوتر."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note ache score at day end beside break count. Most women see breaks pay the same day, which keeps the habit alive.", bodyAr: "سجّلي درجة الوجع نهاية اليوم بجانب عدد الفواصل. معظم النساء يرين الفواصل تنفع في اليوم نفسه، وهذا يبقي العادة حية."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Neck pain comes with arm weakness, numbness, clumsy hands, or pain after injury. Those signs need prompt assessment.", bodyAr: "جاء ألم الرقبة مع ضعف ذراع أو تنميل أو يدان خرقاوان أو ألم بعد إصابة. هذه العلامات تحتاج تقييماً سريعاً."),
        ],
      ),
      RichTopic(
        id: "jt_hot_joint",
        titleEn: "A hot swollen joint is different",
        titleAr: "مفصل حار متورم مختلف",
        summaryEn: "Do not file this under menopause aches.",
        summaryAr: "لا تصنفي هذا تحت أوجاع سن اليأس.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsJointsLabel,
        sourceUrl: srcNhsJointsUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفرق", bodyEn: "General aches differ from one hot, red, swollen joint. Infection, gout and inflammatory arthritis can present this way. Speed of onset matters.", bodyAr: "أوجاع عامة تختلف عن مفصل واحد حار أحمر متورم. الالتهاب والنقرس والتهاب المفاصل الالتهابي قد تظهر هكذا. سرعة البدء تهم."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Rest the joint, note temperature, recent illness, injury, new medicines and alcohol. Photograph swelling beside the other side for comparison.", bodyAr: "أريحي المفصل، سجّلي الحرارة ومرضاً حديثاً وإصابة وأدوية جديدة وكحولاً. صوّري التورم بجانب الجهة الأخرى للمقارنة."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Track onset hour, fever, pain score and movement loss. Sudden severe joint pain is urgent information, not a wait-and-see note.", bodyAr: "سجّلي ساعة البدء والحمى ودرجة الألم وفقد الحركة. ألم مفصل شديد مفاجئ معلومة عاجلة، لا ملاحظة انتظار."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "A joint is hot and swollen, especially with fever or inability to bear weight. Seek same-day urgent care.", bodyAr: "كان مفصل حاراً ومتورماً، خصوصاً مع حمى أو عجز عن تحمل الوزن. اطلبي رعاية عاجلة في اليوم نفسه."),
        ],
      ),
    ],
  ),
  RichCategory(
    id: "energy",
    titleEn: "Energy and fatigue",
    titleAr: "الطاقة والتعب",
    subtitleEn: "Tiredness with many possible roots",
    subtitleAr: "تعب بجذور ممكنة كثيرة",
    colorValue: 0xFFC28A2B,
    iconName: "bolt",
    topics: [
      RichTopic(
        id: "en_many_causes",
        titleEn: "Fatigue has many roots",
        titleAr: "للتعب جذور كثيرة",
        summaryEn: "Sleep, mood, anaemia, thyroid, load.",
        summaryAr: "نوم ومزاج وفقر دم وغدة وحمل.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Fatigue in these years can come from broken sleep, low mood, anaemia, thyroid problems, pain, medicines or sheer load. Menopause is one piece, rarely the only piece.", bodyAr: "التعب في هذه السنوات قد يأتي من نوم متقطع أو مزاج منخفض أو فقر دم أو مشاكل غدة أو ألم أو أدوية أو حمل صرف. سن اليأس قطعة واحدة، نادراً القطعة الوحيدة."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Fix sleep first, move daily, eat regular protein-rich meals. Then judge remaining fatigue honestly. Energy often returns in layers, not overnight.", bodyAr: "أصلحي النوم أولاً، تحركي يومياً، كلي وجبات منتظمة غنية بالبروتين. ثم احكمي على التعب الباقي بصدق. الطاقة غالباً تعود بطبقات، لا بين ليلة وضحاها."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Score energy morning and evening beside sleep, mood, pain and period heaviness. Two weeks separates sleep fatigue from other patterns.", bodyAr: "قيّمي الطاقة صباحاً ومساءً بجانب النوم والمزاج والألم وغزارة الدورة. أسبوعان يفصلان تعب النوم عن أنماط أخرى."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Fatigue persists despite better sleep, or comes with breathlessness, palpitations, weight change or hair loss. Ask about anaemia and thyroid checks.", bodyAr: "استمر التعب رغم نوم أفضل، أو جاء مع ضيق نفس أو خفقان أو تغير وزن أو فقد شعر. اسألي عن فحص فقر الدم والغدة."),
        ],
      ),
      RichTopic(
        id: "en_pacing",
        titleEn: "Pace energy like money",
        titleAr: "نظّمي الطاقة كالمال",
        summaryEn: "Spend on what matters, rest before empty.",
        summaryAr: "أنفقي على ما يهم وارتاحي قبل النفاد.",
        minutes: 2,
        isFree: true,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Energy is a daily budget. Pushing to empty makes tomorrow smaller. Planned rests protect the whole week better than collapse rests.", bodyAr: "الطاقة ميزانية يومية. الدفع حتى النفاد يجعل الغد أصغر. راحات مخططة تحمي الأسبوع كله أفضل من راحات الانهيار."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Put hardest tasks at your best hour. Alternate demanding and light work. Take short rests before exhaustion, with feet up and phone down.", bodyAr: "ضعي أصعب المهام في ساعتك الأفضل. بدّلي عملاً متطلباً وخفيفاً. خذي راحات قصيرة قبل الإنهاك، قدماك مرفوعتان والهاتف موضوع."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note best and worst energy hours for 1 week. Schedule around your real rhythm, not an ideal one.", bodyAr: "سجّلي ساعات الطاقة الأفضل والأسوأ لأسبوع. جدولي حول إيقاعك الحقيقي، لا إيقاع مثالي."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Rest no longer restores you at all, or fatigue follows minor effort for days. That pattern deserves medical review.", bodyAr: "لم تعد الراحة تعيدك أبداً، أو تبع التعب جهداً بسيطاً لأيام. هذا النمط يستحق مراجعة طبية."),
        ],
      ),
      RichTopic(
        id: "en_iron_thyroid",
        titleEn: "Iron, thyroid and tiredness",
        titleAr: "الحديد والغدة والتعب",
        summaryEn: "Two common checks worth asking about.",
        summaryAr: "فحصان شائعان يستحقان السؤال.",
        minutes: 3,
        isFree: false,
        sourceLabel: srcNhsHeavyPeriodsLabel,
        sourceUrl: srcNhsHeavyPeriodsUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Heavy periods can drain iron, causing anaemia, breathlessness and hair shedding. Thyroid problems can mimic menopause fatigue, weight and mood change. Blood tests separate them.", bodyAr: "الدورات الغزيرة قد تستنزف الحديد، مسببة فقر دم وضيق نفس وتساقط شعر. مشاكل الغدة قد تحاكي تعب سن اليأس وتغير الوزن والمزاج. تحاليل الدم تفصل بينها."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Eat iron-rich foods with vitamin C foods at the same meal, such as beans with peppers. Bring period heaviness numbers to the appointment.", bodyAr: "كلي أطعمة غنية بالحديد مع أطعمة فيتامين ج في الوجبة نفسها، كالبقول مع الفلفل. خذي أرقام غزارة الدورة إلى الموعد."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Track tiredness beside period days, palpitations, feeling cold or hot, and weight. Clusters point clinicians to the right tests.", bodyAr: "سجّلي التعب بجانب أيام الدورة والخفقان والشعور بالبرد أو الحر والوزن. التجمعات توجه الأطباء للفحوص الصحيحة."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Tiredness comes with pallor, breathlessness on stairs, fast heartbeat, or major weight change. Ask directly about iron and thyroid testing.", bodyAr: "جاء التعب مع شحوب أو ضيق نفس على الدرج أو ضربات سريعة أو تغير وزن كبير. اسألي مباشرة عن فحص الحديد والغدة."),
        ],
      ),
      RichTopic(
        id: "en_afternoon_slump",
        titleEn: "The afternoon slump",
        titleAr: "هبوط بعد الظهر",
        summaryEn: "Light, movement and lunch shape it.",
        summaryAr: "الضوء والحركة والغداء يشكلونه.",
        minutes: 2,
        isFree: true,
        sourceLabel: srcNhsInsomniaLabel,
        sourceUrl: srcNhsInsomniaUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما يحدث", bodyEn: "Energy naturally dips in early afternoon. Poor sleep, heavy lunch and indoor darkness deepen the dip. Caffeine then can steal the night.", bodyAr: "الطاقة تهبط طبيعياً أول بعد الظهر. سوء النوم وغداء ثقيل وظلام داخلي تعمق الهبوط. الكافيين حينها قد يسرق الليل."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Walk outside after lunch for 10 minutes. Keep lunch protein-rich and not oversized. If you nap, keep it short and early.", bodyAr: "امشي خارجاً بعد الغداء 10 دقائق. اجعلي الغداء غنياً بالبروتين وغير ضخم. إن قلتِ، اجعليها قصيرة ومبكرة."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Score slump depth beside lunch type and walk or no walk. Small experiments find your personal fix within 2 weeks.", bodyAr: "قيّمي عمق الهبوط بجانب نوع الغداء ومشي أو لا مشي. تجارب صغيرة تجد إصلاحك الشخصي خلال أسبوعين."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "You fall asleep at your desk or while driving despite enough night sleep. Strong daytime sleepiness needs assessment.", bodyAr: "نمت على مكتبك أو أثناء القيادة رغم نوم ليلي كافٍ. نعاس نهاري قوي يحتاج تقييماً."),
        ],
      ),
      RichTopic(
        id: "en_rest_vs_sleep",
        titleEn: "Rest is not sleep, both count",
        titleAr: "الراحة ليست نوماً، وكلاهما يُحسب",
        summaryEn: "Quiet wakefulness also restores.",
        summaryAr: "يقظة هادئة تعيد أيضاً.",
        minutes: 2,
        isFree: false,
        sourceLabel: srcNhsInsomniaLabel,
        sourceUrl: srcNhsInsomniaUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفرق", bodyEn: "Sleep repairs body and brain in ways rest cannot fully copy. But quiet rest still lowers stress and pain. Chasing sleep all day can harm night sleep.", bodyAr: "النوم يصلح الجسم والدماغ بطرق لا تنسخها الراحة كلياً. لكن راحة هادئة ما زالت تخفض التوتر والألم. مطاردة النوم طوال اليوم قد تضر نوم الليل."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Take 15 quiet minutes without phone: lying down, breathing slowly, eyes closed. Then get light and movement. Rest, then rise.", bodyAr: "خذي 15 دقيقة هادئة بلا هاتف: استلقاء وتنفس بطيء وعينان مغلقتان. ثم خذي ضوءاً وحركة. ارتاحي، ثم قومي."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note rest breaks beside evening energy and night sleep. Find the rest length that helps without stealing sleepiness.", bodyAr: "سجّلي فواصل الراحة بجانب طاقة المساء ونوم الليل. جدي طول الراحة الذي يساعد دون سرقة النعاس."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "You spend most of the day in bed, or rest and sleep both fail for weeks. Ask about mood, pain and sleep treatment together.", bodyAr: "قضيت معظم اليوم في السرير، أو فشلت الراحة والنوم معاً لأسابيع. اسألي عن علاج المزاج والألم والنوم معاً."),
        ],
      ),
      RichTopic(
        id: "en_persistent",
        titleEn: "Persistent fatigue: act",
        titleAr: "تعب مستمر: تصرفي",
        summaryEn: "Weeks of exhaustion are not a personality trait.",
        summaryAr: "أسابيع إنهاك ليست صفة شخصية.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNiceLabel,
        sourceUrl: srcNiceUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Fatigue lasting weeks, limiting life, deserves a plan: history, examination and targeted tests. Normalising exhaustion delays treatable causes. Your record starts that plan.", bodyAr: "تعب يدوم أسابيع ويحد الحياة يستحق خطة: تاريخ وفحص وتحاليل موجهة. تطبيع الإنهاك يؤخر أسباباً قابلة للعلاج. سجلك يبدأ تلك الخطة."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Bring sleep, mood, period, pain and medicine lists together. One page beats a long story told from memory while exhausted.", bodyAr: "اجمعي قوائم النوم والمزاج والدورة والألم والأدوية معاً. صفحة واحدة أفضل من قصة طويلة تُروى من الذاكرة وأنت منهكة."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Track what fatigue stops you doing each week. Function lost is the clearest measure of severity and recovery.", bodyAr: "سجّلي ما يمنعك التعب من فعله كل أسبوع. الوظيفة المفقودة أوضح مقياس للشدة والتعافي."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Fatigue comes with fever, weight loss, night sweats soaking bed, lumps, or breathlessness. Those combinations need prompt checking.", bodyAr: "جاء التعب مع حمى أو فقد وزن أو عرق ليلي يبلل السرير أو كتل أو ضيق نفس. هذه التركيبات تحتاج فحصاً سريعاً."),
        ],
      ),
    ],
  ),
  RichCategory(
    id: "doctor_prep",
    titleEn: "Doctor visit preparation",
    titleAr: "التحضير لزيارة الطبيب",
    subtitleEn: "Walk in with a record, leave with a plan",
    subtitleAr: "ادخلي بسجل واخرجي بخطة",
    colorValue: 0xFF31597F,
    iconName: "medical_services",
    topics: [
      RichTopic(
        id: "dp_timeline",
        titleEn: "Your one-page timeline",
        titleAr: "خطك الزمني في صفحة واحدة",
        summaryEn: "Dates turn complaints into a diagnosis path.",
        summaryAr: "التواريخ تحول الشكاوى لمسار تشخيص.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNiceLabel,
        sourceUrl: srcNiceUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما هو", bodyEn: "A timeline lists period changes, symptom starts, and major life or health events by date. Clinicians think in timelines. One page respects short appointments.", bodyAr: "خط زمني يسرد تغيرات الدورة وبدء الأعراض وأحداث حياة أو صحة كبيرة بالتواريخ. الأطباء يفكرون بخطوط زمنية. صفحة واحدة تحترم المواعيد القصيرة."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Start from when periods first changed. Add each symptom start month. Mark medicines started or stopped. Update it after every visit.", bodyAr: "ابدئي من متى تغيرت الدورات أول مرة. أضيفي شهر بدء كل عرض. علّمي أدوية بدأت أو توقفت. حدّثيه بعد كل زيارة."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Keep last period date, longest gap, and top symptom counts on the page. Numbers on page one anchor the whole conversation.", bodyAr: "أبقي تاريخ آخر دورة وأطول فجوة وأعداد أهم الأعراض في الصفحة. أرقام الصفحة الأولى تثبّت الحديث كله."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Your timeline shows bleeding after menopause, symptoms before 45, or rapid worsening. Point to those lines first in the visit.", bodyAr: "أظهر خطك الزمني نزيفاً بعد سن اليأس أو أعراضاً قبل 45 أو سوءاً سريعاً. أشيري لتلك الأسطر أولاً في الزيارة."),
        ],
      ),
      RichTopic(
        id: "dp_top3",
        titleEn: "Choose your top 3 symptoms",
        titleAr: "اختاري أهم 3 أعراض",
        summaryEn: "Priority gets treatment; lists get sympathy.",
        summaryAr: "الأولوية تحصل على علاج؛ القوائم على تعاطف.",
        minutes: 2,
        isFree: true,
        sourceLabel: srcNiceLabel,
        sourceUrl: srcNiceUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Appointments are short. Naming the 3 symptoms harming life most focuses treatment. Other symptoms often improve when the top ones are treated.", bodyAr: "المواعيد قصيرة. تسمية 3 أعراض تضر الحياة أكثر تركز العلاج. أعراض أخرى غالباً تتحسن حين تُعالج الأهم."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Rank by life impact: sleep lost, work harmed, mood, pain, intimacy. Say the ranking aloud early. Ask what treating number 1 would involve.", bodyAr: "رتّبي بأثر الحياة: نوم ضائع وعمل متضرر ومزاج وألم وعلاقة. قولي الترتيب بصوت عالٍ مبكراً. اسألي ماذا يشمل علاج رقم 1."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Score top 3 weekly from 1 to 5. After any treatment change, scores show benefit or lack of it clearly.", bodyAr: "قيّمي أهم 3 أسبوعياً من 1 إلى 5. بعد أي تغيير علاج، الدرجات تظهر الفائدة أو غيابها بوضوح."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "A new symptom jumps the queue: bleeding, lump, chest pain, severe mood drop. Urgent symptoms outrank the top 3 always.", bodyAr: "قفز عرض جديد للصدارة: نزيف أو كتلة أو ألم صدر أو هبوط مزاج شديد. الأعراض العاجلة تتقدم أهم 3 دائماً."),
        ],
      ),
      RichTopic(
        id: "dp_medicines_list",
        titleEn: "Bring every medicine list",
        titleAr: "خذي قائمة كل الأدوية",
        summaryEn: "Including vitamins, herbs and occasional pills.",
        summaryAr: "بما فيها الفيتامينات والأعشاب وحبوب أحياناً.",
        minutes: 2,
        isFree: false,
        sourceLabel: srcNiceLabel,
        sourceUrl: srcNiceUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Medicines can cause sweats, mood, sleep, bleeding and fatigue symptoms. Supplements and herbal products count too. Clinicians cannot judge interactions they cannot see.", bodyAr: "الأدوية قد تسبب أعراض عرق ومزاج ونوم ونزيف وتعب. المكملات والمنتجات العشبية تُحسب أيضاً. الأطباء لا يستطيعون الحكم على تفاعلات لا يرونها."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Photograph medicine boxes or keep one updated list in your phone. Include dose timing in your own words and start dates. Bring allergy history too.", bodyAr: "صوّري علب الأدوية أو احتفظي بقائمة محدثة واحدة في هاتفك. ضمّني توقيت الجرعة بكلماتك وتواريخ البدء. خذي تاريخ الحساسية أيضاً."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note symptom changes after any medicine starts or stops. Timing links are easy to miss from memory months later.", bodyAr: "سجّلي تغيرات الأعراض بعد بدء أو توقف أي دواء. روابط التوقيت سهلة الفوات من الذاكرة بعد أشهر."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "A new medicine brings rash, swelling, bleeding, severe mood change or fainting. Seek urgent advice for swelling of lips or breathing trouble.", bodyAr: "جلب دواء جديد طفحاً أو تورماً أو نزيفاً أو تغير مزاج شديداً أو إغماء. اطلبي نصيحة عاجلة لتورم شفاه أو صعوبة تنفس."),
        ],
      ),
      RichTopic(
        id: "dp_hrt_discussion",
        titleEn: "Discussing HRT in plain terms",
        titleAr: "مناقشة العلاج الهرموني ببساطة",
        summaryEn: "Benefits, risks, types: a personal balance.",
        summaryAr: "فوائد ومخاطر وأنواع: توازن شخصي.",
        minutes: 4,
        isFree: true,
        sourceLabel: srcNhsHrtLabel,
        sourceUrl: srcNhsHrtUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما هو", bodyEn: "HRT replaces oestrogen, with a progestogen added if the womb is present to protect its lining. Guidance describes it as the most effective treatment for hot flashes. Types include tablets, patches, gels and local vaginal forms.", bodyAr: "العلاج الهرموني يعوض الإستروجين، مع بروجستوجين مضاف إن وجد الرحم لحماية بطانته. تصفه الإرشادات بأنه أنفع علاج للهبات الساخنة. الأنواع تشمل حبوباً ولاصقات وجلاً وأشكالاً مهبلية موضعية."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Ask about benefits for your top symptoms, bone effects, and risks in absolute numbers for someone like you. Ask how type and route change the balance. Decisions can be revisited.", bodyAr: "اسألي عن الفوائد لأهم أعراضك وأثر العظام والمخاطر بأرقام مطلقة لشخص مثلك. اسألي كيف يغير النوع والطريق التوازن. القرارات يمكن إعادة النظر فيها."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Before any change, record 2 weeks of symptom scores. After starting or changing treatment, compare the same scores. Feelings blur; scores clarify.", bodyAr: "قبل أي تغيير، سجّلي درجات أعراض أسبوعين. بعد بدء أو تغيير العلاج، قارني الدرجات نفسها. المشاعر تضباب؛ الدرجات توضح."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "On HRT you get unscheduled bleeding, leg swelling or pain, chest pain, severe headache or vision change. Seek prompt or urgent advice depending on severity.", bodyAr: "على العلاج الهرموني جاءك نزيف غير مجدول أو تورم أو ألم ساق أو ألم صدر أو صداع شديد أو تغير نظر. اطلبي نصيحة سريعة أو عاجلة بحسب الشدة."),
        ],
      ),
      RichTopic(
        id: "dp_tests",
        titleEn: "Tests: what helps, what misleads",
        titleAr: "التحاليل: ما ينفع وما يضلل",
        summaryEn: "Over 45, symptoms usually diagnose.",
        summaryAr: "بعد 45، الأعراض عادة تشخّص.",
        minutes: 3,
        isFree: false,
        sourceLabel: srcNiceLabel,
        sourceUrl: srcNiceUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "NICE guidance says menopause over 45 is usually diagnosed from symptoms and period pattern, without hormone blood tests. Hormone levels swing widely and can mislead. Under 45, testing matters more.", bodyAr: "تقول إرشادات نايس إن سن اليأس بعد 45 يُشخّص عادة من الأعراض ونمط الدورة، دون تحاليل هرمونات دم. مستويات الهرمونات تتأرجح واسعاً وقد تضلل. تحت 45، الفحص يهم أكثر."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Ask what question each test answers and what changes with the result. Useful tests may include thyroid, anaemia, diabetes, blood pressure and bone checks.", bodyAr: "اسألي أي سؤال يجيب كل فحص وماذا يتغير بالنتيجة. فحوص مفيدة قد تشمل الغدة وفقر الدم والسكري وضغط الدم والعظام."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Keep test names, dates and results together. Ask for copies or portal access. Your future clinicians thank your past record-keeping.", bodyAr: "احتفظي بأسماء الفحوص وتواريخها ونتائجها معاً. اطلبي نسخاً أو دخول بوابة. أطباؤك المستقبليون يشكرون تسجيلك السابق."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Symptoms start before 45, periods stop before 40, or results and symptoms disagree strongly. Ask about specialist referral pathways.", bodyAr: "بدأت الأعراض قبل 45، أو توقفت الدورات قبل 40، أو اختلفت النتائج والأعراض بقوة. اسألي عن مسارات الإحالة للتخصصي."),
        ],
      ),
      RichTopic(
        id: "dp_not_heard",
        titleEn: "If you do not feel heard",
        titleAr: "إن لم تشعري أنك مسموعة",
        summaryEn: "Calm persistence, second opinions, follow-up.",
        summaryAr: "إصرار هادئ وآراء ثانية ومتابعة.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNiceLabel,
        sourceUrl: srcNiceUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Some women are told to simply endure symptoms that guidance says are treatable. Being unheard is a system problem, not your failure. Records and clear asks change conversations.", bodyAr: "بعض النساء يُقال لهن تحملي أعراضاً تقول الإرشادات إنها قابلة للعلاج. عدم السماع مشكلة نظام، لا فشلك. السجلات وطلبات واضحة تغير الأحاديث."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Say the impact plainly: sleep lost, work harmed, life shrunk. Ask what options exist, what happens if you wait, and when to return. Ask for the plan in writing.", bodyAr: "قولي الأثر بوضوح: نوم ضائع وعمل متضرر وحياة ضاقت. اسألي ما الخيارات وماذا يحدث إن انتظرت ومتى تعودين. اطلبي الخطة مكتوبة."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note visit date, advice given, and agreed follow-up. If symptoms continue, returning with scores shows persistence with evidence.", bodyAr: "سجّلي تاريخ الزيارة والنصيحة المعطاة والمتابعة المتفق عليها. إن استمرت الأعراض، العودة بدرجات تظهر إصراراً بدليل."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "You leave without a plan while symptoms harm life. Ask for another clinician or menopause specialist referral. Seeking a second opinion is reasonable care.", bodyAr: "غادرت بلا خطة والأعراض تضر الحياة. اطلبي طبيباً آخر أو إحالة لتخصصي سن يأس. طلب رأي ثانٍ رعاية معقولة."),
        ],
      ),
    ],
  ),
  RichCategory(
    id: "daily_habits",
    titleEn: "Daily habits and routines",
    titleAr: "عادات وروتين يومي",
    subtitleEn: "Small anchors that steady the whole system",
    subtitleAr: "مراسٍ صغيرة تثبّت النظام كله",
    colorValue: 0xFF2E7D5B,
    iconName: "wb_sunny",
    topics: [
      RichTopic(
        id: "dh_morning_light",
        titleEn: "Morning light anchor",
        titleAr: "مرساة ضوء الصباح",
        summaryEn: "Ten outdoor minutes set the day.",
        summaryAr: "عشر دقائق خارجاً تضبط اليوم.",
        minutes: 2,
        isFree: true,
        sourceLabel: srcNhsInsomniaLabel,
        sourceUrl: srcNhsInsomniaUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Morning daylight sets body clock, mood and night sleepiness. Indoor light is far weaker than outdoor light, even on cloudy days.", bodyAr: "ضوء النهار الصباحي يضبط ساعة الجسم والمزاج ونعاس الليل. ضوء الداخل أضعف بكثير من ضوء الخارج، حتى في أيام غائمة."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Walk, garden, or drink morning tea outside. Combine light with movement for double effect. In dark winters, go out at midday too.", bodyAr: "امشي أو اعملي بالحديقة أو اشربي شاي الصباح خارجاً. اجمعي الضوء مع الحركة لأثر مضاعف. في شتاء مظلم، اخرجي ظهراً أيضاً."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Tick morning light days beside mood and sleep scores. Two weeks usually convinces sceptics.", bodyAr: "علّمي أيام ضوء الصباح بجانب درجات المزاج والنوم. أسبوعان عادة يقنعان المشككة."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Low mood follows seasons strongly or winter functioning collapses. Ask about seasonal mood treatment options.", bodyAr: "تبع المزاج المنخفض الفصول بقوة أو انهار أداء الشتاء. اسألي عن خيارات علاج المزاج الموسمي."),
        ],
      ),
      RichTopic(
        id: "dh_movement_snacks",
        titleEn: "Movement snacks all day",
        titleAr: "وجبات حركة خفيفة طوال اليوم",
        summaryEn: "Two minutes often beats one workout rarely.",
        summaryAr: "دقيقتان غالباً أفضل من تمرين نادر واحد.",
        minutes: 2,
        isFree: true,
        sourceLabel: srcNhsHeartLabel,
        sourceUrl: srcNhsHeartUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Long sitting stiffens joints, slows metabolism and dulls mood. Brief movement breaks reverse all three. Total daily movement matters beyond formal exercise.", bodyAr: "الجلوس الطويل يتيبس المفاصل ويبطئ التمثيل ويبهت المزاج. فواصل حركة قصيرة تعكس الثلاثة. حركة اليوم الكلية تهم أكثر من التمرين الرسمي."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Stand during calls, climb stairs, do heel raises while kettle boils. Set a gentle hourly reminder. Attach movement to existing habits.", bodyAr: "قفي أثناء المكالمات، اصعدي الدرج، ارفعي الكعبين أثناء غلي الماء. اضبطي تذكيراً لطيفاً كل ساعة. اربطي الحركة بعادات موجودة."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Count movement breaks daily for 1 week. Watch evening stiffness and sleep change as breaks rise.", bodyAr: "عدّي فواصل الحركة يومياً لأسبوع. راقبي تيبس المساء والنوم يتغيران مع صعود الفواصل."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Movement causes chest pain, severe breathlessness or dizziness. Stop and seek medical advice before pushing through.", bodyAr: "سببت الحركة ألم صدر أو ضيق نفس شديداً أو دواراً. توقفي واطلبي نصيحة طبية قبل الدفع عبرها."),
        ],
      ),
      RichTopic(
        id: "dh_meal_rhythm",
        titleEn: "A steady meal rhythm",
        titleAr: "إيقاع وجبات ثابت",
        summaryEn: "Regular fuel, steadier energy and mood.",
        summaryAr: "وقود منتظم وطاقة ومزاج أثبت.",
        minutes: 2,
        isFree: false,
        sourceLabel: srcNhsDiabetesLabel,
        sourceUrl: srcNhsDiabetesUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Long gaps then large meals swing blood sugar, hunger and energy. Regular meals with protein and fibre flatten those swings. Rhythm beats perfection.", bodyAr: "فجوات طويلة ثم وجبات كبيرة تؤرجح سكر الدم والجوع والطاقة. وجبات منتظمة ببروتين وألياف تسطّح تلك الأرجحات. الإيقاع أفضل من الكمال."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Eat breakfast with protein, lunch before extreme hunger, dinner not too late. Keep a planned snack ready for long afternoons.", bodyAr: "كلي فطوراً ببروتين وغداء قبل جوع شديد وعشاء غير متأخر جداً. أبقي وجبة خفيفة مخططة جاهزة لعصريات طويلة."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note meal times beside energy and flash scores for 3 days. Late heavy dinners often explain bad nights.", bodyAr: "سجّلي أوقات الوجبات بجانب درجات الطاقة والهبات لثلاثة أيام. عشاء ثقيل متأخر غالباً يفسر ليالي سيئة."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "You have diabetes, kidney disease or eating disorder history. Ask for personal nutrition guidance rather than general rules.", bodyAr: "لديك سكري أو مرض كلى أو تاريخ اضطراب أكل. اطلبي إرشاد تغذية شخصياً بدل قواعد عامة."),
        ],
      ),
      RichTopic(
        id: "dh_hydration",
        titleEn: "Hydration without obsession",
        titleAr: "ترطيب دون هوس",
        summaryEn: "Thirst, urine colour and headaches guide you.",
        summaryAr: "العطش ولون البول والصداع يوجهونك.",
        minutes: 2,
        isFree: true,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Sweats, heat and bladder worry can push women to drink too little. Dehydration worsens headache, constipation, fatigue and urine infection risk. Balance is the goal.", bodyAr: "العرق والحرارة وقلق المثانة قد تدفع النساء لشرب قليل جداً. الجفاف يزيد الصداع والإمساك والتعب وخطر التهاب البول. التوازن هو الهدف."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Keep water visible where you work. Drink with meals and after sweats. Pale straw urine usually signals enough fluid.", bodyAr: "أبقي الماء مرئياً حيث تعملين. اشربي مع الوجبات وبعد العرق. بول أصفر فاتح عادة يشير لسائل كافٍ."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note headache days beside fluid intake roughly. Many women find a simple link and a simple fix.", bodyAr: "سجّلي أيام الصداع بجانب شرب السوائل تقريباً. كثيرات يجدن رابطاً بسيطاً وإصلاحاً بسيطاً."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Thirst is extreme with frequent urination, or you have heart or kidney fluid limits. Ask for personal fluid guidance.", bodyAr: "كان العطش شديداً مع تبول متكرر، أو لديك حدود سوائل قلب أو كلى. اطلبي إرشاد سوائل شخصياً."),
        ],
      ),
      RichTopic(
        id: "dh_evening_shutdown",
        titleEn: "Evening shutdown ritual",
        titleAr: "طقس إغلاق المساء",
        summaryEn: "Close the day before the day closes you.",
        summaryAr: "أغلقي اليوم قبل أن يغلقك اليوم.",
        minutes: 2,
        isFree: false,
        sourceLabel: srcNhsInsomniaLabel,
        sourceUrl: srcNhsInsomniaUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Unfinished tasks buzz in the mind at night. A short shutdown ritual parks them on paper. The brain sleeps better with a trusted list.", bodyAr: "مهام غير منجزة تطن في الذهن ليلاً. طقس إغلاق قصير يوقفها على ورق. الدماغ ينام أفضل مع قائمة موثوقة."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Write tomorrow top 3, lay out clothes, cool the bedroom, dim lights. Same order nightly becomes a sleep signal.", bodyAr: "اكتبي أهم 3 للغد، جهّزي الملابس، برّدي غرفة النوم، خففي الأضواء. الترتيب نفسه ليلياً يصبح إشارة نوم."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Tick shutdown nights beside time to fall asleep. Ritual effect usually shows within 2 weeks.", bodyAr: "علّمي ليالي الإغلاق بجانب وقت بدء النوم. أثر الطقس عادة يظهر خلال أسبوعين."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Night worry remains overwhelming despite rituals. Ask about anxiety treatment and structured sleep therapy.", bodyAr: "بقي قلق الليل ساحقاً رغم الطقوس. اسألي عن علاج القلق وعلاج النوم المنظم."),
        ],
      ),
      RichTopic(
        id: "dh_weekly_review",
        titleEn: "The weekly 10-minute review",
        titleAr: "مراجعة أسبوعية 10 دقائق",
        summaryEn: "See patterns, choose one change.",
        summaryAr: "انظري الأنماط واختاري تغييراً واحداً.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNiceLabel,
        sourceUrl: srcNiceUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما الفكرة", bodyEn: "Daily tracking without review is just collecting. A weekly review turns numbers into one chosen change. One change weekly compounds into a different year.", bodyAr: "تسجيل يومي بلا مراجعة مجرد جمع. مراجعة أسبوعية تحول الأرقام لتغيير واحد مختار. تغيير واحد أسبوعياً يتراكم لسنة مختلفة."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Same day weekly: look at sleep, flashes, mood, movement. Ask what helped, what harmed, what to test next. Write the one test down.", bodyAr: "اليوم نفسه أسبوعياً: انظري النوم والهبات والمزاج والحركة. اسألي ما ساعد وما ضر وماذا تختبرين تالياً. اكتبي الاختبار الواحد."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Keep weekly averages, not only daily scores. Averages reveal progress daily noise hides.", bodyAr: "احتفظي بمتوسطات أسبوعية، لا درجات يومية فقط. المتوسطات تكشف تقدماً تخفيه ضوضاء اليوم."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Weekly averages worsen for a month despite your tests. Bring reviews to a clinician and ask for the next level of help.", bodyAr: "ساءت المتوسطات الأسبوعية لشهر رغم اختباراتك. خذي المراجعات للطبيب واطلبي المستوى التالي من المساعدة."),
        ],
      ),
    ],
  ),
  RichCategory(
    id: "myths_plans",
    titleEn: "Myths, checklists and plans",
    titleAr: "خرافات وقوائم وخطط",
    subtitleEn: "Clear answers and ready-made starting plans",
    subtitleAr: "إجابات واضحة وخطط بدء جاهزة",
    colorValue: 0xFF5A6E46,
    iconName: "checklist",
    topics: [
      RichTopic(
        id: "mp_endure_myth",
        titleEn: "Myth: you must just endure it",
        titleAr: "خرافة: يجب أن تتحملي فقط",
        summaryEn: "Guidance lists real treatment options.",
        summaryAr: "الإرشادات تذكر خيارات علاج حقيقية.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNiceLabel,
        sourceUrl: srcNiceUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "The myth", titleAr: "الخرافة", bodyEn: "Many women hear menopause suffering is natural and must be endured. Natural does not mean untreatable. Guidance describes hormonal and non-hormonal options for symptoms.", bodyAr: "كثيرات يسمعن أن معاناة سن اليأس طبيعية ويجب تحملها. طبيعي لا يعني غير قابل للعلاج. تصف الإرشادات خيارات هرمونية وغير هرمونية للأعراض."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Judge symptoms by life impact, not by what others endured. If sleep, work or mood are harmed, treatment discussion is reasonable at any severity.", bodyAr: "احكمي على الأعراض بأثر الحياة، لا بما تحمله غيرك. إن تضرر النوم أو العمل أو المزاج، نقاش العلاج معقول عند أي شدة."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Track life impact weekly: nights broken, work harmed, plans cancelled. Impact numbers counter the endure-it message with facts.", bodyAr: "سجّلي أثر الحياة أسبوعياً: ليالٍ متقطعة وعمل متضرر وخطط ملغاة. أرقام الأثر تقابل رسالة التحمل بحقائق."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Symptoms shrink your life and you have not discussed options. Ask what guidance recommends for someone with your history.", bodyAr: "ضيّقت الأعراض حياتك ولم تناقشي الخيارات. اسألي ماذا توصي الإرشادات لشخص بتاريخك."),
        ],
      ),
      RichTopic(
        id: "mp_blood_test_myth",
        titleEn: "Myth: a blood test proves it",
        titleAr: "خرافة: تحليل دم يثبته",
        summaryEn: "Over 45, symptoms and periods diagnose.",
        summaryAr: "بعد 45، الأعراض والدورة تشخّص.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNiceLabel,
        sourceUrl: srcNiceUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "The myth", titleAr: "الخرافة", bodyEn: "Hormone blood levels swing day to day in perimenopause. A single result can look normal during strong symptoms. NICE guidance advises against relying on such tests over 45.", bodyAr: "مستويات هرمونات الدم تتأرجح يوماً بيوم في ما قبل انقطاع الطمث. نتيجة واحدة قد تبدو طبيعية أثناء أعراض قوية. إرشادات نايس تنصح بعدم الاعتماد على تلك الفحوص بعد 45."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Bring symptom and period records instead of chasing hormone numbers. Ask which tests answer real questions: thyroid, anaemia, diabetes, bone.", bodyAr: "خذي سجلات الأعراض والدورة بدل مطاردة أرقام الهرمونات. اسألي أي فحوص تجيب أسئلة حقيقية: غدة وفقر دم وسكري وعظام."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Track cycle length and symptom scores together. That pair is the diagnostic picture guidance describes.", bodyAr: "سجّلي طول الدورة ودرجات الأعراض معاً. ذلك الزوج هو الصورة التشخيصية التي تصفها الإرشادات."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "You are under 45 with symptoms, or periods stopped under 40. Testing and specialist input matter much more then.", bodyAr: "عمرك تحت 45 مع أعراض، أو توقفت الدورات تحت 40. الفحص ومدخل التخصصي يهمان أكثر بكثير حينها."),
        ],
      ),
      RichTopic(
        id: "mp_hrt_myths",
        titleEn: "Myth: HRT is for everyone, or no one",
        titleAr: "خرافة: العلاج الهرموني للجميع أو لا أحد",
        summaryEn: "Truth sits in personal balance.",
        summaryAr: "الحقيقة في توازن شخصي.",
        minutes: 4,
        isFree: false,
        sourceLabel: srcNhsHrtLabel,
        sourceUrl: srcNhsHrtUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "The myth", titleAr: "الخرافة", bodyEn: "HRT headlines swing between miracle and danger. Guidance is calmer: benefits and risks depend on age, timing, type, route and personal history. Absolute numbers beat headlines.", bodyAr: "عناوين العلاج الهرموني تتأرجح بين معجزة وخطر. الإرشادات أهدأ: الفوائد والمخاطر تعتمد على العمر والتوقيت والنوع والطريق والتاريخ الشخصي. أرقام مطلقة أفضل من عناوين."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Ask a clinician for benefits and risks in numbers per 1000 women like you, over a set time. Ask about non-hormonal alternatives too, so choice is real.", bodyAr: "اطلبي من الطبيب فوائد ومخاطر بأرقام لكل 1000 امرأة مثلك، عبر مدة محددة. اسألي عن بدائل غير هرمونية أيضاً، فيكون الاختيار حقيقياً."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Record your top symptoms and personal risk factors before the discussion. Decisions fit better when both sides are written.", bodyAr: "سجّلي أهم أعراضك وعوامل خطرك الشخصية قبل النقاش. القرارات تناسب أكثر حين يُكتب الطرفان."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "You have breast cancer history, clots, stroke, liver disease or unexplained bleeding. Specialist advice shapes hormone decisions in those histories.", bodyAr: "لديك تاريخ سرطان ثدي أو جلطات أو سكتة أو مرض كبد أو نزيف غير مفسر. نصيحة تخصصية تشكل قرارات الهرمونات في تلك التواريخ."),
        ],
      ),
      RichTopic(
        id: "mp_seven_day_plan",
        titleEn: "A 7-day starter plan",
        titleAr: "خطة بدء 7 أيام",
        summaryEn: "One anchor per day, no overhaul.",
        summaryAr: "مرساة واحدة يومياً، بلا انقلاب كامل.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما هي", bodyEn: "Day 1 morning light walk. Day 2 cool bedroom setup. Day 3 protein breakfast. Day 4 movement breaks. Day 5 caffeine cutoff test. Day 6 strength session. Day 7 weekly review.", bodyAr: "اليوم 1 مشي ضوء صباح. اليوم 2 تجهيز غرفة باردة. اليوم 3 فطور بروتين. اليوم 4 فواصل حركة. اليوم 5 اختبار قطع كافيين. اليوم 6 جلسة قوة. اليوم 7 مراجعة أسبوعية."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Keep each day small enough to succeed tired. Success builds identity: a woman who follows her plan. Repeat the week before adding more.", bodyAr: "أبقي كل يوم صغيراً يكفي للنجاح وأنت متعبة. النجاح يبني هوية: امرأة تتبع خطتها. كرري الأسبوع قبل إضافة المزيد."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Tick each anchor and score sleep, mood and flashes daily. After 7 days, keep the 3 anchors that helped most.", bodyAr: "علّمي كل مرساة وقيّمي النوم والمزاج والهبات يومياً. بعد 7 أيام، احتفظي بالمراسي 3 التي ساعدت أكثر."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Even small anchors feel impossible due to exhaustion or low mood. That itself is clinical information worth sharing promptly.", bodyAr: "بدت حتى مراسٍ صغيرة مستحيلة بسبب إنهاك أو مزاج منخفض. ذلك بذاته معلومة طبية تستحق المشاركة قريباً."),
        ],
      ),
      RichTopic(
        id: "mp_flare_plan",
        titleEn: "A flare-day plan",
        titleAr: "خطة يوم اشتعال",
        summaryEn: "Decide in calm, use in storm.",
        summaryAr: "قرري في هدوء واستخدمي في عاصفة.",
        minutes: 3,
        isFree: false,
        sourceLabel: srcNhsMenopauseLabel,
        sourceUrl: srcNhsMenopauseUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما هي", bodyEn: "Some days flashes, pain, fog and mood all spike together. A written flare plan removes decisions when capacity is lowest. Kindness plus structure works.", bodyAr: "بعض الأيام ترتفع الهبات والألم والضباب والمزاج معاً. خطة اشتعال مكتوبة تزيل القرارات حين القدرة أخفض. لطف مع بنية ينجح."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Flare kit: fan, water, spare top, simple food, pain comfort tools, one person to message. Cancel or shrink non-essential tasks without guilt debate.", bodyAr: "عدة اشتعال: مروحة وماء وبلوزة احتياطية وطعام بسيط وأدوات راحة ألم وشخص واحد للمراسلة. ألغي أو صغّري مهام غير أساسية دون جدال ذنب."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Note flare triggers: sleep, stress, cycle, heat, alcohol. Flares often announce themselves a day early in your data.", bodyAr: "سجّلي محفزات الاشتعال: نوم وتوتر ودورة وحرارة وكحول. الاشتعالات غالباً تعلن نفسها قبل يوم في بياناتك."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Flare days become most days, or work and relationships keep breaking. Ask for treatment review; flare plans support care, not replace it.", bodyAr: "أصبحت أيام الاشتعال معظم الأيام، أو استمر كسر العمل والعلاقات. اطلبي مراجعة علاج؛ خطط الاشتعال تدعم الرعاية، لا تحل محلها."),
        ],
      ),
      RichTopic(
        id: "mp_monthly_review",
        titleEn: "A monthly review plan",
        titleAr: "خطة مراجعة شهرية",
        summaryEn: "Numbers, body checks, one next step.",
        summaryAr: "أرقام وفحوص جسم وخطوة تالية واحدة.",
        minutes: 3,
        isFree: true,
        sourceLabel: srcNiceLabel,
        sourceUrl: srcNiceUrl,
        blocks: [
          RichBlock(kind: "what", titleEn: "What it is", titleAr: "ما هي", bodyEn: "Monthly review joins symptom averages, waist, blood pressure if you measure it, period dates and mood. Trends guide decisions better than single days.", bodyAr: "مراجعة شهرية تجمع متوسطات الأعراض والخصر وضغط الدم إن قسته وتواريخ الدورة والمزاج. الاتجاهات توجه القرارات أفضل من أيام واحدة."),
          RichBlock(kind: "helps", titleEn: "What helps day to day", titleAr: "ما يساعد كل يوم", bodyEn: "Same date monthly, 15 minutes, one page. Celebrate one improvement in writing. Choose one test for next month, not five.", bodyAr: "التاريخ نفسه شهرياً، 15 دقيقة، صفحة واحدة. احتفلي بتحسن واحد كتابة. اختاري اختباراً واحداً للشهر التالي، لا خمسة."),
          RichBlock(kind: "track", titleEn: "Track this", titleAr: "سجّلي هذا", bodyEn: "Keep monthly pages in order. Three pages show direction; 12 pages show a year of evidence for any clinician.", bodyAr: "أبقي الصفحات الشهرية مرتبة. ثلاث صفحات تظهر اتجاهاً؛ 12 صفحة تظهر سنة دليل لأي طبيب."),
          RichBlock(kind: "doctor", titleEn: "See a doctor if", titleAr: "راجعي الطبيب إذا", bodyEn: "Three monthly reviews worsen in a row, or new red-flag symptoms appear. Book review and bring the pages.", bodyAr: "ساءت ثلاث مراجعات شهرية متتالية، أو ظهرت أعراض تحذير جديدة. احجزي مراجعة وخذي الصفحات."),
        ],
      ),
    ],
  ),
];

// ---------------------------------------------------------------------------
// Doctor questions: 40, grouped, each with why it helps to ask.
// ---------------------------------------------------------------------------

const List<DoctorQuestion> doctorQuestions = [
  DoctorQuestion(id: "dq01", groupEn: "Diagnosis", groupAr: "التشخيص", questionEn: "Do my symptoms and period pattern fit perimenopause?", questionAr: "هل تناسب أعراضي ونمط دورتي ما قبل انقطاع الطمث؟", whyEn: "Starts from your record, not a single test.", whyAr: "يبدأ من سجلك، لا من فحص واحد.", isFree: true),
  DoctorQuestion(id: "dq02", groupEn: "Diagnosis", groupAr: "التشخيص", questionEn: "Could thyroid, anaemia or another cause explain part of this?", questionAr: "هل تستطيع الغدة أو فقر الدم أو سبب آخر تفسير جزء من هذا؟", whyEn: "Mimic conditions are common and treatable.", whyAr: "حالات محاكية شائعة وقابلة للعلاج.", isFree: true),
  DoctorQuestion(id: "dq03", groupEn: "Diagnosis", groupAr: "التشخيص", questionEn: "Do I need any blood tests, and what would each result change?", questionAr: "هل أحتاج تحاليل دم، وماذا تغير كل نتيجة؟", whyEn: "Tests should answer real questions.", whyAr: "التحاليل يجب أن تجيب أسئلة حقيقية.", isFree: true),
  DoctorQuestion(id: "dq04", groupEn: "Diagnosis", groupAr: "التشخيص", questionEn: "I am under 45. Does that change testing or referral?", questionAr: "عمري تحت 45. هل يغير ذلك الفحص أو الإحالة؟", whyEn: "Early menopause needs different care.", whyAr: "سن اليأس المبكر يحتاج رعاية مختلفة.", isFree: false),
  DoctorQuestion(id: "dq05", groupEn: "Symptoms", groupAr: "الأعراض", questionEn: "Which of my top 3 symptoms should we treat first, and why?", questionAr: "أي أهم 3 أعراض لدي نعالج أولاً، ولماذا؟", whyEn: "Priority focuses the plan.", whyAr: "الأولوية تركز الخطة.", isFree: true),
  DoctorQuestion(id: "dq06", groupEn: "Symptoms", groupAr: "الأعراض", questionEn: "What options exist for hot flashes besides HRT?", questionAr: "ما الخيارات الموجودة للهبات غير العلاج الهرموني؟", whyEn: "Non-hormonal options exist in guidance.", whyAr: "خيارات غير هرمونية موجودة في الإرشادات.", isFree: true),
  DoctorQuestion(id: "dq07", groupEn: "Symptoms", groupAr: "الأعراض", questionEn: "Is my sleep problem driven by sweats, anxiety, or both?", questionAr: "هل مشكلة نومي يقودها العرق أم القلق أم كلاهما؟", whyEn: "Cause decides treatment order.", whyAr: "السبب يقرر ترتيب العلاج.", isFree: false),
  DoctorQuestion(id: "dq08", groupEn: "Symptoms", groupAr: "الأعراض", questionEn: "Can we discuss CBT for insomnia, mood or flashes?", questionAr: "هل نناقش العلاج المعرفي السلوكي للأرق أو المزاج أو الهبات؟", whyEn: "Structured therapy has lasting effect.", whyAr: "علاج منظم له أثر دائم.", isFree: true),
  DoctorQuestion(id: "dq09", groupEn: "HRT", groupAr: "العلاج الهرموني", questionEn: "What benefits would HRT likely give my top symptoms?", questionAr: "ما الفوائد المرجحة للعلاج الهرموني لأهم أعراضي؟", whyEn: "Benefit must be personal, not general.", whyAr: "الفائدة يجب أن تكون شخصية، لا عامة.", isFree: true),
  DoctorQuestion(id: "dq10", groupEn: "HRT", groupAr: "العلاج الهرموني", questionEn: "What are my risks in absolute numbers, per 1000 women like me?", questionAr: "ما مخاطري بأرقام مطلقة، لكل 1000 امرأة مثلي؟", whyEn: "Absolute numbers beat scary headlines.", whyAr: "أرقام مطلقة أفضل من عناوين مخيفة.", isFree: true),
  DoctorQuestion(id: "dq11", groupEn: "HRT", groupAr: "العلاج الهرموني", questionEn: "How do tablet, patch and gel differ for someone with my history?", questionAr: "كيف تختلف الحبوب واللاصق والجل لشخص بتاريخي؟", whyEn: "Route changes risk balance.", whyAr: "الطريق يغير توازن الخطر.", isFree: false),
  DoctorQuestion(id: "dq12", groupEn: "HRT", groupAr: "العلاج الهرموني", questionEn: "Do I need a progestogen, and what choices exist?", questionAr: "هل أحتاج بروجستوجين، وما الخيارات الموجودة؟", whyEn: "Womb lining protection is essential.", whyAr: "حماية بطانة الرحم أساسية.", isFree: true),
  DoctorQuestion(id: "dq13", groupEn: "HRT", groupAr: "العلاج الهرموني", questionEn: "What bleeding pattern should I expect, and what bleeding is a warning?", questionAr: "ما نمط النزيف المتوقع، وما النزيف التحذيري؟", whyEn: "Knowing warnings prevents panic and delay.", whyAr: "معرفة التحذيرات تمنع الذعر والتأخير.", isFree: true),
  DoctorQuestion(id: "dq14", groupEn: "HRT", groupAr: "العلاج الهرموني", questionEn: "How long would we try this before judging benefit?", questionAr: "كم نجرب هذا قبل الحكم على الفائدة؟", whyEn: "A review date makes trials honest.", whyAr: "تاريخ مراجعة يجعل التجارب صادقة.", isFree: false),
  DoctorQuestion(id: "dq15", groupEn: "HRT", groupAr: "العلاج الهرموني", questionEn: "When and how would we review or stop HRT in future?", questionAr: "متى وكيف نراجع أو نوقف العلاج الهرموني مستقبلاً؟", whyEn: "Exit planning is part of starting.", whyAr: "تخطيط الخروج جزء من البدء.", isFree: true),
  DoctorQuestion(id: "dq16", groupEn: "Bleeding", groupAr: "النزيف", questionEn: "Is my heavy bleeding safe to watch, or does it need investigation?", questionAr: "هل نزفي الغزير آمن للمراقبة، أم يحتاج فحصاً؟", whyEn: "Heavy bleeding can hide fibroids or anaemia.", whyAr: "نزيف غزير قد يخفي أليافاً أو فقر دم.", isFree: true),
  DoctorQuestion(id: "dq17", groupEn: "Bleeding", groupAr: "النزيف", questionEn: "Should I be checked for anaemia and iron deficiency?", questionAr: "هل يجب فحصي لفقر الدم ونقص الحديد؟", whyEn: "Iron loss explains deep fatigue.", whyAr: "فقد الحديد يفسر تعباً عميقاً.", isFree: true),
  DoctorQuestion(id: "dq18", groupEn: "Bleeding", groupAr: "النزيف", questionEn: "I bled after 12 months without a period. How fast will I be seen?", questionAr: "نزفت بعد 12 شهراً بلا دورة. كم بسرعة سأُرى؟", whyEn: "Postmenopausal bleeding needs prompt checking.", whyAr: "نزيف بعد سن اليأس يحتاج فحصاً سريعاً.", isFree: true),
  DoctorQuestion(id: "dq19", groupEn: "Bleeding", groupAr: "النزيف", questionEn: "What contraception suits me now, and when can I stop it?", questionAr: "ما منع الحمل المناسب لي الآن، ومتى أوقفه؟", whyEn: "Pregnancy remains possible in perimenopause.", whyAr: "الحمل يبقى ممكناً في ما قبل انقطاع الطمث.", isFree: false),
  DoctorQuestion(id: "dq20", groupEn: "Mood", groupAr: "المزاج", questionEn: "Is this low mood, anxiety, menopause, or a mix?", questionAr: "هل هذا مزاج منخفض أم قلق أم سن يأس أم خليط؟", whyEn: "Mixes need combined treatment.", whyAr: "الخلائط تحتاج علاجاً مركباً.", isFree: true),
  DoctorQuestion(id: "dq21", groupEn: "Mood", groupAr: "المزاج", questionEn: "What talking therapy is available, and how do I access it?", questionAr: "ما العلاج بالكلام المتوفر، وكيف أصل إليه؟", whyEn: "Access routes are often unclear.", whyAr: "طرق الوصول غالباً غير واضحة.", isFree: true),
  DoctorQuestion(id: "dq22", groupEn: "Mood", groupAr: "المزاج", questionEn: "Could my medicines be affecting mood, sleep or desire?", questionAr: "هل تستطيع أدويتي التأثير في المزاج أو النوم أو الرغبة؟", whyEn: "Medicine effects are often missed.", whyAr: "آثار الأدوية غالباً تُفوّت.", isFree: false),
  DoctorQuestion(id: "dq23", groupEn: "Bone", groupAr: "العظام", questionEn: "What is my fracture risk, in plain numbers?", questionAr: "ما خطر الكسر لدي، بأرقام بسيطة؟", whyEn: "Risk numbers guide bone decisions.", whyAr: "أرقام الخطر توجه قرارات العظام.", isFree: true),
  DoctorQuestion(id: "dq24", groupEn: "Bone", groupAr: "العظام", questionEn: "Do I need a bone density scan?", questionAr: "هل أحتاج فحص كثافة عظام؟", whyEn: "Scans suit some risk profiles.", whyAr: "الفحوص تناسب بعض ملفات الخطر.", isFree: true),
  DoctorQuestion(id: "dq25", groupEn: "Bone", groupAr: "العظام", questionEn: "Is my calcium and vitamin D intake enough for me?", questionAr: "هل كالسيوم وفيتامين د لدي كافيان لي؟", whyEn: "Personal diet and sun exposure differ.", whyAr: "الغذاء الشخصي والتعرض للشمس يختلفان.", isFree: false),
  DoctorQuestion(id: "dq26", groupEn: "Heart", groupAr: "القلب", questionEn: "What is my overall heart risk, and what lowers it most?", questionAr: "ما خطر قلبي الكلي، وما يخفضه أكثر؟", whyEn: "One biggest lever focuses effort.", whyAr: "رافعة واحدة أكبر تركز الجهد.", isFree: true),
  DoctorQuestion(id: "dq27", groupEn: "Heart", groupAr: "القلب", questionEn: "Is my blood pressure controlled at home readings?", questionAr: "هل ضغط دمي مضبوط في قراءات البيت؟", whyEn: "Home averages guide treatment.", whyAr: "متوسطات البيت توجه العلاج.", isFree: true),
  DoctorQuestion(id: "dq28", groupEn: "Heart", groupAr: "القلب", questionEn: "Should cholesterol or diabetes be checked this year?", questionAr: "هل يجب فحص الكوليسترول أو السكري هذا العام؟", whyEn: "Silent risks need scheduled checks.", whyAr: "مخاطر صامتة تحتاج فحوصاً مجدولة.", isFree: false),
  DoctorQuestion(id: "dq29", groupEn: "Intimacy and bladder", groupAr: "العلاقة والمثانة", questionEn: "What can help vaginal dryness and pain?", questionAr: "ما يساعد جفاف المهبل والألم؟", whyEn: "Local options are often overlooked.", whyAr: "خيارات موضعية غالباً تُغفل.", isFree: true),
  DoctorQuestion(id: "dq30", groupEn: "Intimacy and bladder", groupAr: "العلاقة والمثانة", questionEn: "Is local vaginal oestrogen an option for me?", questionAr: "هل الإستروجين المهبلي الموضعي خيار لي؟", whyEn: "Guidance describes it separately from systemic HRT.", whyAr: "تصفه الإرشادات منفصلاً عن الهرمونات الجهازية.", isFree: true),
  DoctorQuestion(id: "dq31", groupEn: "Intimacy and bladder", groupAr: "العلاقة والمثانة", questionEn: "What help exists for urgency and leaks?", questionAr: "ما المساعدة الموجودة للإلحاح والتسرب؟", whyEn: "Bladder training and therapy help many.", whyAr: "تدريب المثانة والعلاج يساعدان كثيرات.", isFree: false),
  DoctorQuestion(id: "dq32", groupEn: "Intimacy and bladder", groupAr: "العلاقة والمثانة", questionEn: "I keep getting urine infections. What is the plan?", questionAr: "أستمر بالإصابة بالتهابات بول. ما الخطة؟", whyEn: "Repeated infections need prevention thinking.", whyAr: "التهابات متكررة تحتاج تفكير منع.", isFree: true),
  DoctorQuestion(id: "dq33", groupEn: "Body", groupAr: "الجسم", questionEn: "Could joint pain be inflammatory rather than menopause aches?", questionAr: "هل يستطيع ألم المفاصل أن يكون التهابياً لا أوجاع سن يأس؟", whyEn: "Inflammatory arthritis needs early treatment.", whyAr: "التهاب مفاصل التهابي يحتاج علاجاً مبكراً.", isFree: true),
  DoctorQuestion(id: "dq34", groupEn: "Body", groupAr: "الجسم", questionEn: "Is my brain fog typical, or does memory need assessment?", questionAr: "هل ضباب دماغي نمطي، أم تحتاج الذاكرة تقييماً؟", whyEn: "Examples plus examination settle fear.", whyAr: "أمثلة مع فحص تحسم الخوف.", isFree: false),
  DoctorQuestion(id: "dq35", groupEn: "Body", groupAr: "الجسم", questionEn: "What weight support is realistic and kind for me?", questionAr: "ما دعم الوزن الواقعي واللطيف لي؟", whyEn: "Sustainable support beats crash diets.", whyAr: "دعم مستدام أفضل من حميات قاسية.", isFree: true),
  DoctorQuestion(id: "dq36", groupEn: "Screening", groupAr: "الفحوص الوقائية", questionEn: "Am I up to date with breast and cervical screening?", questionAr: "هل أنا محدثة في فحص الثدي وعنق الرحم؟", whyEn: "Screening dates slip during busy years.", whyAr: "تواريخ الفحص تنزلق في سنوات مشغولة.", isFree: true),
  DoctorQuestion(id: "dq37", groupEn: "Screening", groupAr: "الفحوص الوقائية", questionEn: "Which vaccines should I check at my age?", questionAr: "أي لقاحات يجب أن أفحص في عمري؟", whyEn: "Age-based vaccines are easy to miss.", whyAr: "لقاحات بحسب العمر سهلة الفوات.", isFree: false),
  DoctorQuestion(id: "dq38", groupEn: "Plan", groupAr: "الخطة", questionEn: "What exactly are we trying, and when do we review it?", questionAr: "ماذا نجرب بالضبط، ومتى نراجعه؟", whyEn: "A dated plan prevents drifting.", whyAr: "خطة مؤرخة تمنع الانجراف.", isFree: true),
  DoctorQuestion(id: "dq39", groupEn: "Plan", groupAr: "الخطة", questionEn: "What symptoms should make me return sooner or seek urgent care?", questionAr: "أي أعراض تجعلني أعود أسرع أو أطلب رعاية عاجلة؟", whyEn: "Warning lists protect you between visits.", whyAr: "قوائم تحذير تحميك بين الزيارات.", isFree: true),
  DoctorQuestion(id: "dq40", groupEn: "Plan", groupAr: "الخطة", questionEn: "If this does not help, what is the next step or referral?", questionAr: "إن لم يساعد هذا، ما الخطوة التالية أو الإحالة؟", whyEn: "Knowing next steps reduces helplessness.", whyAr: "معرفة الخطوات التالية تقلل العجز.", isFree: false),
];

// ---------------------------------------------------------------------------
// FAQs and myths: 40, plain answers, named sources.
// ---------------------------------------------------------------------------

const List<Faq> richFaqs = [
  Faq(id: "faq01", questionEn: "At what age does menopause usually happen?", questionAr: "في أي عمر يحدث سن اليأس عادة؟", answerEn: "Most women reach menopause between 45 and 55, average about 51. Symptoms can start years before the last period.", answerAr: "معظم النساء يبلغن سن اليأس بين 45 و55، والمتوسط نحو 51. الأعراض قد تبدأ قبل آخر دورة بسنوات.", isMyth: false, sourceLabel: srcNhsMenopauseLabel, sourceUrl: srcNhsMenopauseUrl, isFree: true),
  Faq(id: "faq02", questionEn: "Myth: menopause happens overnight.", questionAr: "خرافة: سن اليأس يحدث بين ليلة وضحاها.", answerEn: "Perimenopause usually lasts years, with symptoms rising and falling. Menopause itself is one date: the last period, confirmed 12 months later.", answerAr: "ما قبل انقطاع الطمث عادة يدوم سنوات، مع أعراض تصعد وتهبط. سن اليأس نفسه تاريخ واحد: آخر دورة، يُؤكد بعد 12 شهراً.", isMyth: true, sourceLabel: srcNiceLabel, sourceUrl: srcNiceUrl, isFree: true),
  Faq(id: "faq03", questionEn: "Can symptoms start while periods are still regular?", questionAr: "هل تبدأ الأعراض والدورة منتظمة بعد؟", answerEn: "Yes. Sleep, mood, flashes and brain fog can start before cycle changes are obvious. Tracking both together reveals the pattern.", answerAr: "نعم. النوم والمزاج والهبات وضباب الدماغ قد تبدأ قبل وضوح تغير الدورة. تسجيلهما معاً يكشف النمط.", isMyth: false, sourceLabel: srcNhsMenopauseLabel, sourceUrl: srcNhsMenopauseUrl, isFree: true),
  Faq(id: "faq04", questionEn: "Myth: a blood test will tell me exactly where I am.", questionAr: "خرافة: تحليل دم سيخبرني بالضبط أين أنا.", answerEn: "Over 45, hormone levels swing too much for one test to stage you. Symptoms plus period pattern guide diagnosis in NICE guidance.", answerAr: "بعد 45، مستويات الهرمونات تتأرجح كثيراً لفحص واحد أن يحدد مرحلتك. الأعراض مع نمط الدورة توجه التشخيص في إرشادات نايس.", isMyth: true, sourceLabel: srcNiceLabel, sourceUrl: srcNiceUrl, isFree: true),
  Faq(id: "faq05", questionEn: "How long do hot flashes last?", questionAr: "كم تدوم الهبات الساخنة؟", answerEn: "It varies widely: some women have them briefly, others for many years. Severity and life impact matter more than a predicted end date.", answerAr: "يختلف واسعاً: بعض النساء لديهن لفترة قصيرة، وأخريات لسنوات كثيرة. الشدة وأثر الحياة يهمان أكثر من تاريخ انتهاء متوقع.", isMyth: false, sourceLabel: srcNhsMenopauseLabel, sourceUrl: srcNhsMenopauseUrl, isFree: false),
  Faq(id: "faq06", questionEn: "Myth: if I still have periods, it cannot be menopause symptoms.", questionAr: "خرافة: إن كانت دورتي موجودة، لا يمكن أن تكون أعراض سن يأس.", answerEn: "Perimenopause symptoms happen while periods continue, often irregularly. Regular periods do not rule out early symptoms either.", answerAr: "أعراض ما قبل انقطاع الطمث تحدث والدورات مستمرة، غالباً باضطراب. دورات منتظمة لا تنفي أعراضاً مبكرة أيضاً.", isMyth: true, sourceLabel: srcNhsMenopauseLabel, sourceUrl: srcNhsMenopauseUrl, isFree: true),
  Faq(id: "faq07", questionEn: "Can I still get pregnant in perimenopause?", questionAr: "هل أستطيع الحمل في ما قبل انقطاع الطمث؟", answerEn: "Yes, pregnancy remains possible until menopause is confirmed. Discuss contraception and when stopping is safe for you.", answerAr: "نعم، الحمل يبقى ممكناً حتى يُؤكد سن اليأس. ناقشي منع الحمل ومتى يكون الإيقاف آمناً لك.", isMyth: false, sourceLabel: srcNiceLabel, sourceUrl: srcNiceUrl, isFree: true),
  Faq(id: "faq08", questionEn: "Myth: HRT delays menopause, so symptoms return worse later.", questionAr: "خرافة: العلاج الهرموني يؤخر سن اليأس، فتعود الأعراض أسوأ لاحقاً.", answerEn: "HRT treats symptoms while used; it does not pause the underlying transition. Symptoms may return after stopping for some women, usually milder with age.", answerAr: "العلاج الهرموني يعالج الأعراض أثناء استخدامه؛ لا يوقف المرحلة الأساسية. الأعراض قد تعود بعد الإيقاف لبعض النساء، عادة أخف مع العمر.", isMyth: true, sourceLabel: srcNhsHrtLabel, sourceUrl: srcNhsHrtUrl, isFree: false),
  Faq(id: "faq09", questionEn: "Is HRT the only treatment for flashes?", questionAr: "هل العلاج الهرموني العلاج الوحيد للهبات؟", answerEn: "No. Guidance also describes non-hormonal medicines and CBT for flashes. A clinician can compare options for your history.", answerAr: "لا. تصف الإرشادات أيضاً أدوية غير هرمونية وعلاجاً معرفياً سلوكياً للهبات. يستطيع الطبيب مقارنة الخيارات لتاريخك.", isMyth: false, sourceLabel: srcNiceLabel, sourceUrl: srcNiceUrl, isFree: true),
  Faq(id: "faq10", questionEn: "Myth: natural products are automatically safe.", questionAr: "خرافة: المنتجات الطبيعية آمنة تلقائياً.", answerEn: "Natural does not mean safe or effective. Herbal products can interact with medicines and vary in strength. Tell your clinician what you take.", answerAr: "طبيعي لا يعني آمناً أو فعالاً. منتجات عشبية قد تتفاعل مع أدوية وتختلف قوتها. أخبري طبيبك بما تأخذينه.", isMyth: true, sourceLabel: srcNiceLabel, sourceUrl: srcNiceUrl, isFree: true),
  Faq(id: "faq11", questionEn: "Why do I wake at 3 in the morning?", questionAr: "لماذا أستيقظ في الثالثة فجراً؟", answerEn: "Night sweats, anxiety, bladder trips and lighter sleep all peak then for many women. Tracking heat and thoughts at waking separates causes.", answerAr: "العرق الليلي والقلق وزيارات الحمام ونوم أخف كلها تبلغ ذروتها حينها لكثيرات. تسجيل الحرارة والأفكار عند الاستيقاظ يفصل الأسباب.", isMyth: false, sourceLabel: srcNhsInsomniaLabel, sourceUrl: srcNhsInsomniaUrl, isFree: true),
  Faq(id: "faq12", questionEn: "Myth: brain fog means dementia is starting.", questionAr: "خرافة: ضباب الدماغ يعني بدء الخرف.", answerEn: "Menopause brain fog is common and usually improves. Memory loss disrupting daily life or worsening steadily needs assessment instead.", answerAr: "ضباب دماغ سن اليأس شائع وعادة يتحسن. فقد ذاكرة يعطل الحياة اليومية أو يسوء بثبات يحتاج تقييماً بدل ذلك.", isMyth: true, sourceLabel: srcNhsMenopauseLabel, sourceUrl: srcNhsMenopauseUrl, isFree: true),
  Faq(id: "faq13", questionEn: "Will my mood return to normal?", questionAr: "هل يعود مزاجي طبيعياً؟", answerEn: "For many women mood steadies after the transition, especially when sleep improves. Persistent low mood deserves treatment now, not waiting.", answerAr: "لكثيرات يثبت المزاج بعد المرحلة، خصوصاً حين يتحسن النوم. مزاج منخفض مستمر يستحق علاجاً الآن، لا انتظاراً.", isMyth: false, sourceLabel: srcNhsDepressionLabel, sourceUrl: srcNhsDepressionUrl, isFree: false),
  Faq(id: "faq14", questionEn: "Myth: anxiety at this age is just personality change.", questionAr: "خرافة: القلق في هذا العمر مجرد تغير شخصية.", answerEn: "New anxiety is a recognised menopause symptom for many women. It responds to sleep, therapy, and sometimes menopause treatment.", answerAr: "قلق جديد عرض سن يأس معروف لكثيرات. يستجيب للنوم والعلاج بالكلام وأحياناً علاج سن اليأس.", isMyth: true, sourceLabel: srcNhsAnxietyLabel, sourceUrl: srcNhsAnxietyUrl, isFree: true),
  Faq(id: "faq15", questionEn: "Why are my periods heavier now?", questionAr: "لماذا دوراتي أغزر الآن؟", answerEn: "Hormone shifts can thicken womb lining, and fibroids become more common. Heavy bleeding deserves checking, especially with anaemia signs.", answerAr: "تغير الهرمونات قد يسمّك بطانة الرحم، والألياف تصبح أشيع. نزيف غزير يستحق فحصاً، خصوصاً مع علامات فقر دم.", isMyth: false, sourceLabel: srcNhsHeavyPeriodsLabel, sourceUrl: srcNhsHeavyPeriodsUrl, isFree: true),
  Faq(id: "faq16", questionEn: "Myth: bleeding after menopause is just a late period.", questionAr: "خرافة: نزيف بعد سن اليأس مجرد دورة متأخرة.", answerEn: "Any bleeding after 12 months without a period needs prompt medical checking. Do not watch and wait, even for one spot.", answerAr: "أي نزيف بعد 12 شهراً بلا دورة يحتاج فحصاً طبياً سريعاً. لا تراقبي وتنتظري، حتى لبقعة واحدة.", isMyth: true, sourceLabel: srcNhsMenopauseLabel, sourceUrl: srcNhsMenopauseUrl, isFree: true),
  Faq(id: "faq17", questionEn: "Does menopause weaken bones?", questionAr: "هل يضعف سن اليأس العظام؟", answerEn: "Bone loss speeds up around menopause. Movement, calcium-rich food, vitamin D and not smoking protect bone; some women need treatment.", answerAr: "فقد العظام يسرع حول سن اليأس. الحركة وطعام غني بالكالسيوم وفيتامين د وترك التدخين تحمي العظم؛ بعض النساء يحتجن علاجاً.", isMyth: false, sourceLabel: srcNhsOsteoporosisLabel, sourceUrl: srcNhsOsteoporosisUrl, isFree: false),
  Faq(id: "faq18", questionEn: "Myth: only old women get osteoporosis.", questionAr: "خرافة: النساء المسنات فقط يصبن بهشاشة العظام.", answerEn: "Bone thinning starts around menopause, decades before many fractures. Early habits and risk checks prevent later breaks.", answerAr: "ترقق العظام يبدأ حول سن اليأس، قبل كسور كثيرة بعقود. عادات مبكرة وفحوص خطر تمنع كسوراً لاحقة.", isMyth: true, sourceLabel: srcNhsOsteoporosisLabel, sourceUrl: srcNhsOsteoporosisUrl, isFree: true),
  Faq(id: "faq19", questionEn: "Why is my waist growing if I eat the same?", questionAr: "لماذا يكبر خصري وأنا آكل نفسه؟", answerEn: "Fat storage shifts to the abdomen and muscle mass falls, lowering energy burn. Strength training and protein meals push back.", answerAr: "تخزين الدهن ينتقل للبطن وكتلة العضلات تنخفض، فيقل حرق الطاقة. تدريب القوة ووجبات البروتين تقاوم.", isMyth: false, sourceLabel: srcNhsMenopauseLabel, sourceUrl: srcNhsMenopauseUrl, isFree: true),
  Faq(id: "faq20", questionEn: "Myth: weight gain now is unavoidable and untreatable.", questionAr: "خرافة: زيادة الوزن الآن حتمية وغير قابلة للعلاج.", answerEn: "Gain is common but not destiny. Sleep, movement, muscle, meal rhythm and medical support all change the trend.", answerAr: "الزيادة شائعة لكنها ليست قدراً. النوم والحركة والعضلات وإيقاع الوجبات ودعم طبي كلها تغير الاتجاه.", isMyth: true, sourceLabel: srcNhsDiabetesLabel, sourceUrl: srcNhsDiabetesUrl, isFree: false),
  Faq(id: "faq21", questionEn: "Is vaginal dryness permanent without treatment?", questionAr: "هل جفاف المهبل دائم دون علاج؟", answerEn: "Dryness usually persists or worsens without treatment, unlike flashes. Moisturisers, lubricants and local oestrogen options can help.", answerAr: "الجفاف عادة يستمر أو يسوء دون علاج، بخلاف الهبات. مرطبات ومزلقات وخيارات إستروجين موضعي قد تساعد.", isMyth: false, sourceLabel: srcNiceLabel, sourceUrl: srcNiceUrl, isFree: true),
  Faq(id: "faq22", questionEn: "Myth: bladder leaks are just ageing, nothing helps.", questionAr: "خرافة: تسرب المثانة مجرد تقدم عمر، لا شيء يساعد.", answerEn: "Pelvic floor training, bladder training, caffeine changes and treatments help many women. Leaks shrinking life deserve care.", answerAr: "تدريب قاع الحوض وتدريب المثانة وتغير الكافيين وعلاجات تساعد كثيرات. تسرب يضيّق الحياة يستحق رعاية.", isMyth: true, sourceLabel: srcNhsBladderLabel, sourceUrl: srcNhsBladderUrl, isFree: true),
  Faq(id: "faq23", questionEn: "Why do joints ache more now?", questionAr: "لماذا تؤلم المفاصل أكثر الآن؟", answerEn: "Hormone change, ageing, weight load and poor sleep all add joint pain. Movement and strengthening usually help more than rest alone.", answerAr: "تغير الهرمونات والتقدم بالعمر وحمل الوزن وسوء النوم كلها تضيف ألم مفاصل. الحركة والتقوية عادة تساعد أكثر من الراحة وحدها.", isMyth: false, sourceLabel: srcNhsJointsLabel, sourceUrl: srcNhsJointsUrl, isFree: false),
  Faq(id: "faq24", questionEn: "Myth: exercise will wear my joints out faster.", questionAr: "خرافة: التمرين سيبلي مفاصلي أسرع.", answerEn: "Appropriate exercise strengthens muscle supporting joints and usually reduces pain. Start low, build slowly, adjust for flares.", answerAr: "تمرين مناسب يقوي عضلات تدعم المفاصل وعادة يقلل الألم. ابدئي منخفضاً وتقدمي ببطء وعدّلي للاشتعالات.", isMyth: true, sourceLabel: srcNhsJointsLabel, sourceUrl: srcNhsJointsUrl, isFree: true),
  Faq(id: "faq25", questionEn: "Does heart risk really change after menopause?", questionAr: "هل يتغير خطر القلب فعلاً بعد سن اليأس؟", answerEn: "Yes, blood pressure and cholesterol often rise and heart risk catches up with men. Knowing your numbers matters now.", answerAr: "نعم، ضغط الدم والكوليسترول غالباً يرتفعان وخطر القلب يلحق بالرجال. معرفة أرقامك تهم الآن.", isMyth: false, sourceLabel: srcNhsHeartLabel, sourceUrl: srcNhsHeartUrl, isFree: true),
  Faq(id: "faq26", questionEn: "Myth: chest pain in women is usually just anxiety.", questionAr: "خرافة: ألم الصدر عند النساء عادة مجرد قلق.", answerEn: "Anxiety can mimic heart pain, but heart pain must never be assumed away. Pressure, breathlessness or spreading pain needs urgent care.", answerAr: "القلق قد يحاكي ألم القلب، لكن ألم القلب يجب ألا يُفترض بعيداً أبداً. ضغط أو ضيق نفس أو ألم منتشر يحتاج رعاية عاجلة.", isMyth: true, sourceLabel: srcNhsHeartLabel, sourceUrl: srcNhsHeartUrl, isFree: true),
  Faq(id: "faq27", questionEn: "Why is my skin itching with no rash?", questionAr: "لماذا يحك جلدي بلا طفح؟", answerEn: "Dry thin skin and hormone shifts can itch without rash. Widespread itch with yellowing, dark urine or weight loss needs checking.", answerAr: "جلد جاف رقيق وتغير هرمونات قد يحكان بلا طفح. حكة واسعة مع اصفرار أو بول داكن أو فقد وزن تحتاج فحصاً.", isMyth: false, sourceLabel: srcNhsMenopauseLabel, sourceUrl: srcNhsMenopauseUrl, isFree: false),
  Faq(id: "faq28", questionEn: "Myth: hair loss now means I will go bald.", questionAr: "خرافة: فقد الشعر الآن يعني سأصبح صلعاء.", answerEn: "Thinning at the parting is common; total baldness is not the usual pattern. Patchy, rapid or scarring loss needs assessment.", answerAr: "ترقق عند الفرق شائع؛ صلع كلي ليس النمط المعتاد. فقد بقعي أو سريع أو مندّب يحتاج تقييماً.", isMyth: true, sourceLabel: srcNhsMenopauseLabel, sourceUrl: srcNhsMenopauseUrl, isFree: true),
  Faq(id: "faq29", questionEn: "Can menopause affect desire and intimacy?", questionAr: "هل يؤثر سن اليأس في الرغبة والعلاقة؟", answerEn: "Yes, through dryness, pain, sleep, mood and body changes. Treating pain first and talking plainly helps many couples.", answerAr: "نعم، عبر الجفاف والألم والنوم والمزاج وتغير الجسم. علاج الألم أولاً وكلام واضح يساعد أزواجاً كثيرين.", isMyth: false, sourceLabel: srcNhsMenopauseLabel, sourceUrl: srcNhsMenopauseUrl, isFree: true),
  Faq(id: "faq30", questionEn: "Myth: low desire means the relationship is failing.", questionAr: "خرافة: رغبة منخفضة تعني العلاقة تفشل.", answerEn: "Desire changes are body and life signals, not verdicts on love. Pain, exhaustion and stress are common roots worth treating.", answerAr: "تغير الرغبة إشارات جسم وحياة، لا أحكام على الحب. الألم والإنهاك والتوتر جذور شائعة تستحق العلاج.", isMyth: true, sourceLabel: srcNhsMenopauseLabel, sourceUrl: srcNhsMenopauseUrl, isFree: false),
  Faq(id: "faq31", questionEn: "What if menopause comes before 45?", questionAr: "ماذا إن جاء سن اليأس قبل 45؟", answerEn: "Early menopause needs medical assessment and usually hormone treatment discussion for bone and heart protection. Do not simply wait.", answerAr: "سن يأس مبكر يحتاج تقييماً طبياً وعادة نقاش علاج هرموني لحماية العظم والقلب. لا تنتظري فقط.", isMyth: false, sourceLabel: srcNiceLabel, sourceUrl: srcNiceUrl, isFree: true),
  Faq(id: "faq32", questionEn: "Myth: after hysterectomy, menopause cannot happen.", questionAr: "خرافة: بعد استئصال الرحم، لا يحدث سن يأس.", answerEn: "If ovaries remain, menopause still occurs at the usual age, without periods to mark it. Symptoms and age guide assessment.", answerAr: "إن بقي المبيضان، يحدث سن اليأس في العمر المعتاد، دون دورات تعلّمه. الأعراض والعمر يوجهان التقييم.", isMyth: true, sourceLabel: srcNiceLabel, sourceUrl: srcNiceUrl, isFree: true),
  Faq(id: "faq33", questionEn: "Do I still need screening after menopause?", questionAr: "هل ما زلت أحتاج فحوصاً وقائية بعد سن اليأس؟", answerEn: "Yes, breast and cervical screening continue as invited by age. Ask what you are due and keep dates recorded.", answerAr: "نعم، فحص الثدي وعنق الرحم يستمر كما تُدعين بحسب العمر. اسألي عما يحين لك وأبقي التواريخ مسجلة.", isMyth: false, sourceLabel: srcNhsMenopauseLabel, sourceUrl: srcNhsMenopauseUrl, isFree: false),
  Faq(id: "faq34", questionEn: "Myth: I should stop tracking once periods stop.", questionAr: "خرافة: يجب أن أوقف التسجيل حين تتوقف الدورات.", answerEn: "Symptoms, bone, heart, mood and bladder health still benefit from tracking. Monthly review keeps trends visible.", answerAr: "الأعراض والعظام والقلب والمزاج وصحة المثانة ما زالت تستفيد من التسجيل. مراجعة شهرية تبقي الاتجاهات مرئية.", isMyth: true, sourceLabel: srcNiceLabel, sourceUrl: srcNiceUrl, isFree: true),
  Faq(id: "faq35", questionEn: "Can stress make symptoms worse?", questionAr: "هل يجعل التوتر الأعراض أسوأ؟", answerEn: "Yes, stress amplifies flashes, sleep loss, pain and anxiety. Load reduction is treatment support, not weakness.", answerAr: "نعم، التوتر يضخم الهبات وفقد النوم والألم والقلق. تقليل الحمل دعم علاج، لا ضعف.", isMyth: false, sourceLabel: srcNhsAnxietyLabel, sourceUrl: srcNhsAnxietyUrl, isFree: true),
  Faq(id: "faq36", questionEn: "Myth: everyone needs HRT for bone protection.", questionAr: "خرافة: كل امرأة تحتاج علاجاً هرمونياً لحماية العظام.", answerEn: "Bone protection depends on personal fracture risk. Exercise, food, fall prevention and sometimes bone medicines or HRT are discussed individually.", answerAr: "حماية العظام تعتمد على خطر كسر شخصي. تمرين وطعام ومنع سقوط وأحياناً أدوية عظام أو هرمونات تُناقش فردياً.", isMyth: true, sourceLabel: srcNhsOsteoporosisLabel, sourceUrl: srcNhsOsteoporosisUrl, isFree: false),
  Faq(id: "faq37", questionEn: "What helps night sweats most at home?", questionAr: "ما يساعد العرق الليلي أكثر في البيت؟", answerEn: "Cool bedroom, light layers, fan, spare night clothes, and treating flashes if home measures fail. Track wake-ups to judge effect.", answerAr: "غرفة باردة وطبقات خفيفة ومروحة وملابس نوم احتياطية وعلاج الهبات إن فشلت إجراءات البيت. سجّلي الاستيقاظات للحكم على الأثر.", isMyth: false, sourceLabel: srcNhsMenopauseLabel, sourceUrl: srcNhsMenopauseUrl, isFree: true),
  Faq(id: "faq38", questionEn: "Myth: sleeping pills are the long-term answer to insomnia.", questionAr: "خرافة: حبوب منومة هي جواب الأرق طويل المدى.", answerEn: "Structured CBT for insomnia has lasting effect without dependence risk. Sleeping medicines are usually short-term only, if used.", answerAr: "علاج معرفي سلوكي منظم للأرق له أثر دائم دون خطر اعتماد. أدوية منومة عادة قصيرة المدى فقط، إن استخدمت.", isMyth: true, sourceLabel: srcNhsInsomniaLabel, sourceUrl: srcNhsInsomniaUrl, isFree: true),
  Faq(id: "faq39", questionEn: "When should I seek urgent help?", questionAr: "متى أطلب مساعدة عاجلة؟", answerEn: "Chest pressure, sudden weakness or speech change, severe bleeding, fever with hot swollen joint, or thoughts of harming yourself need urgent care.", answerAr: "ضغط صدر أو ضعف مفاجئ أو تغير كلام أو نزيف شديد أو حمى مع مفصل حار متورم أو أفكار إيذاء نفس تحتاج رعاية عاجلة.", isMyth: false, sourceLabel: srcNiceLabel, sourceUrl: srcNiceUrl, isFree: true),
  Faq(id: "faq40", questionEn: "Myth: asking for help means I am making a fuss.", questionAr: "خرافة: طلب المساعدة يعني أنني أثير ضجة.", answerEn: "Symptoms harming sleep, work, mood or intimacy deserve care. Guidance exists because treatment helps. Asking clearly is good self-care.", answerAr: "أعراض تضر النوم أو العمل أو المزاج أو العلاقة تستحق رعاية. الإرشادات موجودة لأن العلاج يساعد. السؤال بوضوح عناية ذاتية جيدة.", isMyth: true, sourceLabel: srcNiceLabel, sourceUrl: srcNiceUrl, isFree: true),
];

// ---------------------------------------------------------------------------
// Checklists: 12, each with 7 steps in English and Arabic.
// ---------------------------------------------------------------------------

const List<Checklist> richChecklists = [
  Checklist(
    id: "cl_appointment",
    titleEn: "Appointment-ready checklist",
    titleAr: "قائمة جاهزية الموعد",
    introEn: "Prepare once, reuse every visit.",
    introAr: "حضّري مرة واستخدميها كل زيارة.",
    stepsEn: ["One-page timeline with period changes and symptom starts", "Top 3 symptoms ranked by life impact", "Two weeks of symptom scores", "Full medicine and supplement list", "Blood pressure readings if you measure them", "Your questions written in order", "Agreed plan and review date noted before leaving"],
    stepsAr: ["خط زمني صفحة واحدة بتغير الدورة وبدء الأعراض", "أهم 3 أعراض مرتبة بأثر الحياة", "درجات أعراض أسبوعين", "قائمة كاملة أدوية ومكملات", "قراءات ضغط دم إن قستها", "أسئلتك مكتوبة بالترتيب", "خطة متفق عليها وتاريخ مراجعة مسجلان قبل المغادرة"],
    colorValue: 0xFF31597F,
    iconName: "medical_services",
    isFree: true,
  ),
  Checklist(
    id: "cl_cool_bedroom",
    titleEn: "Cool bedroom checklist",
    titleAr: "قائمة غرفة نوم باردة",
    introEn: "Set up before bed, not at 3 in the morning.",
    introAr: "جهّزي قبل النوم، لا في الثالثة فجراً.",
    stepsEn: ["Room aired and cooled before bedtime", "Fan placed and tested", "Two light blankets instead of one heavy", "Cotton night clothes, spare set nearby", "Small towel on or near pillow", "Cold water by the bed", "Dim night light on bathroom path"],
    stepsAr: ["غرفة مهواة ومبردة قبل النوم", "مروحة موضوعة ومختبرة", "بطانيتان خفيفتان بدل واحدة ثقيلة", "ملابس نوم قطنية وطقم احتياطي قريب", "منشفة صغيرة على الوسادة أو قربها", "ماء بارد قرب السرير", "ضوء ليلي خافت في طريق الحمام"],
    colorValue: 0xFF3D4E8A,
    iconName: "nights_stay",
    isFree: true,
  ),
  Checklist(
    id: "cl_flash_kit",
    titleEn: "Hot flash kit checklist",
    titleAr: "قائمة عدة الهبة الساخنة",
    introEn: "For bag, desk and car.",
    introAr: "للحقيبة والمكتب والسيارة.",
    stepsEn: ["Small fan or folding fan", "Water bottle filled", "Tissues or hand towel", "Spare top in breathable fabric", "Layers you can remove fast", "Seat choice near air or door planned", "Calm short sentence ready if needed"],
    stepsAr: ["مروحة صغيرة أو مروحة قابلة للطي", "قارورة ماء ممتلئة", "مناديل أو منشفة يد", "بلوزة احتياطية بقماش يتنفس", "طبقات تنزعينها بسرعة", "اختيار مقعد قرب هواء أو باب مخطط", "جملة قصيرة هادئة جاهزة عند الحاجة"],
    colorValue: 0xFFC2542B,
    iconName: "whatshot",
    isFree: true,
  ),
  Checklist(
    id: "cl_sleep_week",
    titleEn: "One-week sleep reset",
    titleAr: "إعادة ضبط نوم أسبوع",
    introEn: "Same anchors, seven nights.",
    introAr: "مراسٍ نفسها، سبع ليالٍ.",
    stepsEn: ["Same wake time every day", "Morning light within an hour of waking", "No caffeine after midday", "Movement during the day, not late evening", "Dim lights one hour before bed", "Bedroom cool, dark and quiet", "Sleep score recorded each morning"],
    stepsAr: ["وقت استيقاظ واحد كل يوم", "ضوء صباح خلال ساعة من الاستيقاظ", "بلا كافيين بعد الظهر", "حركة في النهار، لا آخر المساء", "أضواء خافتة قبل النوم بساعة", "غرفة نوم باردة ومظلمة وهادئة", "درجة نوم مسجلة كل صباح"],
    colorValue: 0xFF5B4A8A,
    iconName: "bedtime",
    isFree: false,
  ),
  Checklist(
    id: "cl_bone_week",
    titleEn: "Bone-strong week",
    titleAr: "أسبوع عظام قوية",
    introEn: "Load, food, balance, safety.",
    introAr: "حمل وطعام وتوازن وأمان.",
    stepsEn: ["Two resistance sessions done", "Brisk walking most days", "Calcium food at every meal", "Daylight on skin when season allows", "Balance practice with support nearby", "Home fall traps checked", "Height and fracture history noted yearly"],
    stepsAr: ["جلستا مقاومة منجزتان", "مشي سريع معظم الأيام", "طعام كالسيوم في كل وجبة", "ضوء نهار على الجلد متى سمح الموسم", "تدريب توازن مع دعم قريب", "فخاخ سقوط البيت مفحوصة", "طول وتاريخ كسور مسجلان سنوياً"],
    colorValue: 0xFF6E6259,
    iconName: "health_and_safety",
    isFree: true,
  ),
  Checklist(
    id: "cl_heart_numbers",
    titleEn: "Heart numbers checklist",
    titleAr: "قائمة أرقام القلب",
    introEn: "Know them, date them, trend them.",
    introAr: "اعرفيها وأرّخيها وتابعي اتجاهها.",
    stepsEn: ["Blood pressure measured correctly at home", "Cholesterol result and date recorded", "Blood sugar check date recorded", "Waist measured monthly", "Smoking and alcohol honestly noted", "Family heart history written down", "Overall heart risk discussed in plain numbers"],
    stepsAr: ["ضغط دم مقاس صحيحة في البيت", "نتيجة كوليسترول وتاريخها مسجلان", "تاريخ فحص سكر دم مسجل", "خصر مقاس شهرياً", "تدخين وكحول مسجلان بصدق", "تاريخ قلب عائلي مكتوب", "خطر قلب كلي مناقش بأرقام بسيطة"],
    colorValue: 0xFFA63D40,
    iconName: "monitor_heart",
    isFree: false,
  ),
  Checklist(
    id: "cl_heavy_period",
    titleEn: "Heavy period day checklist",
    titleAr: "قائمة يوم دورة غزيرة",
    introEn: "Protection, rest, numbers.",
    introAr: "حماية وراحة وأرقام.",
    stepsEn: ["Trusted protection plus spares packed", "Dark bottoms chosen without stress", "Iron-rich meal planned", "Rest breaks protected in the day", "Protection count recorded", "Clots, dizziness or breathlessness noted", "Doctor contacted if hourly soaking or faintness"],
    stepsAr: ["حماية موثوقة مع احتياطي معبأ", "ملابس سفلية داكنة مختارة دون توتر", "وجبة غنية بالحديد مخططة", "فواصل راحة محمية في اليوم", "عدد الحماية مسجل", "خثرات أو دوار أو ضيق نفس مسجلة", "طبيب مُتصل به إن بلل كل ساعة أو إغماء"],
    colorValue: 0xFF9C4A5A,
    iconName: "calendar_month",
    isFree: true,
  ),
  Checklist(
    id: "cl_mood_support",
    titleEn: "Low mood support checklist",
    titleAr: "قائمة دعم مزاج منخفض",
    introEn: "Structure carries you while help starts.",
    introAr: "بنية تحملك بينما تبدأ المساعدة.",
    stepsEn: ["Wake time kept steady", "Daylight and short walk done", "Regular meals eaten, not skipped", "One person contacted honestly", "One small pleasant thing planned", "Mood, sleep and interest scored", "Doctor contacted if 2 weeks or worsening"],
    stepsAr: ["وقت استيقاظ ثابت", "ضوء نهار ومشي قصير منجزان", "وجبات منتظمة مأكولة، غير متخطاة", "شخص واحد مُتواصل معه بصدق", "شيء صغير ممتع واحد مخطط", "مزاج ونوم واهتمام مقيّمة", "طبيب مُتصل به إن أسبوعان أو سوء"],
    colorValue: 0xFFB04A6E,
    iconName: "favorite",
    isFree: true,
  ),
  Checklist(
    id: "cl_bladder_diary",
    titleEn: "Bladder diary checklist",
    titleAr: "قائمة مذكرة مثانة",
    introEn: "Three days that guide treatment.",
    introAr: "ثلاثة أيام توجه العلاج.",
    stepsEn: ["Drinks type, amount and time noted", "Toilet trips timed", "Urgency strength scored", "Leaks and triggers recorded", "Caffeine intake marked", "Bowel habit noted", "Diary brought to appointment"],
    stepsAr: ["نوع مشروبات وكمية ووقت مسجلة", "زيارات حمام موقوتة", "قوة إلحاح مقيّمة", "تسرب ومحفزات مسجلة", "تناول كافيين معلّم", "عادة أمعاء مسجلة", "مذكرة مخذوة للموعد"],
    colorValue: 0xFF8A4A7A,
    iconName: "water_drop",
    isFree: false,
  ),
  Checklist(
    id: "cl_work_day",
    titleEn: "Workday fog checklist",
    titleAr: "قائمة ضباب يوم عمل",
    introEn: "Systems beat memory at work.",
    introAr: "أنظمة أفضل من ذاكرة في العمل.",
    stepsEn: ["Top 3 tasks written before email", "Hard task placed at sharpest hour", "25-minute focus blocks with breaks", "Notifications silenced during blocks", "Next step written before switching tasks", "Fan, water and layers ready", "Day closed with tomorrow list"],
    stepsAr: ["أهم 3 مهام مكتوبة قبل البريد", "مهمة صعبة موضوعة في أصفى ساعة", "فترات تركيز 25 دقيقة مع فواصل", "إشعارات مسكتة أثناء الفترات", "خطوة تالية مكتوبة قبل تبديل مهام", "مروحة وماء وطبقات جاهزة", "يوم مغلق بقائمة غد"],
    colorValue: 0xFF2F7A72,
    iconName: "psychology",
    isFree: true,
  ),
  Checklist(
    id: "cl_flare_day",
    titleEn: "Flare-day checklist",
    titleAr: "قائمة يوم اشتعال",
    introEn: "Decided in calm, used in storm.",
    introAr: "مقررة في هدوء، مستخدمة في عاصفة.",
    stepsEn: ["Non-essential tasks cancelled or shrunk", "Cool room, fan and water ready", "Simple protein-rich food planned", "Pain comfort tools within reach", "Short rest before exhaustion", "One trusted person messaged", "Flare triggers noted for review"],
    stepsAr: ["مهام غير أساسية ملغاة أو مصغرة", "غرفة باردة ومروحة وماء جاهزة", "طعام بسيط غني بالبروتين مخطط", "أدوات راحة ألم في المتناول", "راحة قصيرة قبل الإنهاك", "شخص موثوق واحد مراسل", "محفزات اشتعال مسجلة للمراجعة"],
    colorValue: 0xFF5A6E46,
    iconName: "checklist",
    isFree: false,
  ),
  Checklist(
    id: "cl_monthly_review",
    titleEn: "Monthly review checklist",
    titleAr: "قائمة مراجعة شهرية",
    introEn: "Fifteen minutes, one page, one next test.",
    introAr: "خمس عشرة دقيقة وصفحة واحدة واختبار تالٍ واحد.",
    stepsEn: ["Symptom weekly averages compared", "Period dates and gaps updated", "Waist and weight trend noted", "Blood pressure average noted if measured", "Mood and sleep trend reviewed", "One improvement written and celebrated", "One test chosen for next month"],
    stepsAr: ["متوسطات أعراض أسبوعية مقارنة", "تواريخ دورة وفجوات محدثة", "اتجاه خصر ووزن مسجل", "متوسط ضغط دم مسجل إن قيس", "اتجاه مزاج ونوم مراجع", "تحسن واحد مكتوب ومحتفل به", "اختبار واحد مختار للشهر التالي"],
    colorValue: 0xFF2E7D5B,
    iconName: "wb_sunny",
    isFree: true,
  ),
];

// ---------------------------------------------------------------------------
// Daily habit cards: 30 small anchors.
// ---------------------------------------------------------------------------

const List<HabitCard> habitCards = [
  HabitCard(id: "hab01", titleEn: "Morning light walk", titleAr: "مشي ضوء الصباح", bodyEn: "Walk outside 10 minutes within an hour of waking.", bodyAr: "امشي خارجاً 10 دقائق خلال ساعة من الاستيقاظ.", whenEn: "Morning", whenAr: "الصباح", minutes: 10, colorValue: 0xFFC28A2B, iconName: "wb_sunny", isFree: true),
  HabitCard(id: "hab02", titleEn: "Same wake time", titleAr: "وقت استيقاظ واحد", bodyEn: "Wake at the same time daily, even after a bad night.", bodyAr: "استيقظي في الوقت نفسه يومياً، حتى بعد ليلة سيئة.", whenEn: "Morning", whenAr: "الصباح", minutes: 1, colorValue: 0xFF5B4A8A, iconName: "alarm", isFree: true),
  HabitCard(id: "hab03", titleEn: "Protein breakfast", titleAr: "فطور بروتين", bodyEn: "Add eggs, yoghurt, beans or cheese to breakfast.", bodyAr: "أضيفي بيضاً أو لبناً أو بقولاً أو جبناً للفطور.", whenEn: "Morning", whenAr: "الصباح", minutes: 10, colorValue: 0xFF7A6A2F, iconName: "egg", isFree: true),
  HabitCard(id: "hab04", titleEn: "Cool the bedroom early", titleAr: "برّدي غرفة النوم مبكراً", bodyEn: "Air and cool the bedroom before evening.", bodyAr: "هوّي وبرّدي غرفة النوم قبل المساء.", whenEn: "Evening", whenAr: "المساء", minutes: 5, colorValue: 0xFF3D4E8A, iconName: "nights_stay", isFree: true),
  HabitCard(id: "hab05", titleEn: "Fan and water ready", titleAr: "مروحة وماء جاهزان", bodyEn: "Place fan and cold water where you sit most.", bodyAr: "ضعي مروحة وماء بارداً حيث تجلسين غالباً.", whenEn: "Any time", whenAr: "أي وقت", minutes: 2, colorValue: 0xFFC2542B, iconName: "whatshot", isFree: true),
  HabitCard(id: "hab06", titleEn: "Layers today", titleAr: "طبقات اليوم", bodyEn: "Wear breathable layers you can remove fast.", bodyAr: "ارتدي طبقات تتنفس تنزعينها بسرعة.", whenEn: "Morning", whenAr: "الصباح", minutes: 2, colorValue: 0xFFC2542B, iconName: "checkroom", isFree: false),
  HabitCard(id: "hab07", titleEn: "Caffeine cutoff", titleAr: "قطع الكافيين", bodyEn: "No caffeine after midday today; note sleep tonight.", bodyAr: "بلا كافيين بعد الظهر اليوم؛ سجّلي نوم الليلة.", whenEn: "Midday", whenAr: "الظهر", minutes: 1, colorValue: 0xFF5B4A8A, iconName: "coffee", isFree: true),
  HabitCard(id: "hab08", titleEn: "Walk after lunch", titleAr: "مشي بعد الغداء", bodyEn: "Ten brisk minutes after lunch steadies energy.", bodyAr: "عشر دقائق سريعة بعد الغداء تثبّت الطاقة.", whenEn: "Midday", whenAr: "الظهر", minutes: 10, colorValue: 0xFFA63D40, iconName: "directions_walk", isFree: true),
  HabitCard(id: "hab09", titleEn: "Movement breaks", titleAr: "فواصل حركة", bodyEn: "Stand, stretch or climb stairs every hour.", bodyAr: "قفي أو تمددي أو اصعدي درجاً كل ساعة.", whenEn: "Daytime", whenAr: "النهار", minutes: 2, colorValue: 0xFF4A7A5B, iconName: "directions_walk", isFree: false),
  HabitCard(id: "hab10", titleEn: "Sit-to-stand set", titleAr: "مجموعة قيام من كرسي", bodyEn: "Do 8 slow sit-to-stands from a firm chair.", bodyAr: "افعلي 8 قيام بطيء من كرسي ثابت.", whenEn: "Any time", whenAr: "أي وقت", minutes: 3, colorValue: 0xFF6E6259, iconName: "fitness_center", isFree: true),
  HabitCard(id: "hab11", titleEn: "Heel raises", titleAr: "رفع الكعبين", bodyEn: "Hold support and raise heels 10 times slowly.", bodyAr: "أمسكي دعماً وارفعي الكعبين 10 مرات ببطء.", whenEn: "Any time", whenAr: "أي وقت", minutes: 2, colorValue: 0xFF6E6259, iconName: "fitness_center", isFree: false),
  HabitCard(id: "hab12", titleEn: "Pelvic floor set", titleAr: "مجموعة قاع حوض", bodyEn: "Squeeze, hold, relax fully; repeat 8 times.", bodyAr: "اقبضي وامسكي واسترخي تماماً؛ كرري 8 مرات.", whenEn: "Any time", whenAr: "أي وقت", minutes: 3, colorValue: 0xFF8A4A7A, iconName: "water_drop", isFree: true),
  HabitCard(id: "hab13", titleEn: "Calcium at each meal", titleAr: "كالسيوم في كل وجبة", bodyEn: "Add a calcium food to breakfast, lunch and dinner.", bodyAr: "أضيفي طعام كالسيوم للفطور والغداء والعشاء.", whenEn: "Meals", whenAr: "الوجبات", minutes: 5, colorValue: 0xFF6E6259, iconName: "restaurant", isFree: false),
  HabitCard(id: "hab14", titleEn: "Fibre first", titleAr: "ألياف أولاً", bodyEn: "Start lunch with salad, vegetables or beans.", bodyAr: "ابدئي الغداء بسلطة أو خضار أو بقول.", whenEn: "Midday", whenAr: "الظهر", minutes: 5, colorValue: 0xFF2E7D5B, iconName: "restaurant", isFree: true),
  HabitCard(id: "hab15", titleEn: "Water visible", titleAr: "ماء مرئي", bodyEn: "Keep a filled water bottle where you work.", bodyAr: "أبقي قارورة ماء ممتلئة حيث تعملين.", whenEn: "Daytime", whenAr: "النهار", minutes: 1, colorValue: 0xFF31597F, iconName: "water_drop", isFree: true),
  HabitCard(id: "hab16", titleEn: "Moisturise after shower", titleAr: "ترطيب بعد الدش", bodyEn: "Moisturise while skin is still damp.", bodyAr: "رطّبي والجلد ما زال رطباً.", whenEn: "Any time", whenAr: "أي وقت", minutes: 3, colorValue: 0xFFB07A4A, iconName: "spa", isFree: false),
  HabitCard(id: "hab17", titleEn: "Sunscreen by toothbrush", titleAr: "واقي شمس قرب الفرشاة", bodyEn: "Apply to face, neck and hands each morning.", bodyAr: "ضعيه على الوجه والرقبة واليدين كل صباح.", whenEn: "Morning", whenAr: "الصباح", minutes: 2, colorValue: 0xFFB07A4A, iconName: "wb_sunny", isFree: true),
  HabitCard(id: "hab18", titleEn: "One list only", titleAr: "قائمة واحدة فقط", bodyEn: "Write every task on one trusted list.", bodyAr: "اكتبي كل مهمة في قائمة موثوقة واحدة.", whenEn: "Morning", whenAr: "الصباح", minutes: 5, colorValue: 0xFF2F7A72, iconName: "checklist", isFree: true),
  HabitCard(id: "hab19", titleEn: "Focus block", titleAr: "فترة تركيز", bodyEn: "One task, notifications off, 25 minutes.", bodyAr: "مهمة واحدة وإشعارات مغلقة و25 دقيقة.", whenEn: "Daytime", whenAr: "النهار", minutes: 25, colorValue: 0xFF2F7A72, iconName: "psychology", isFree: false),
  HabitCard(id: "hab20", titleEn: "Say it aloud", titleAr: "قوليها بصوت عالٍ", bodyEn: "Say locking, stove off, bag taken as you do them.", bodyAr: "قولي أغلق وأطفئ الموقد وأخذت الحقيبة وأنت تفعلينها.", whenEn: "Any time", whenAr: "أي وقت", minutes: 1, colorValue: 0xFF2F7A72, iconName: "psychology", isFree: true),
  HabitCard(id: "hab21", titleEn: "Slow out-breath", titleAr: "زفير بطيء", bodyEn: "Breathe out longer than in for 2 minutes.", bodyAr: "أخرجي النفس أطول من إدخاله لدقيقتين.", whenEn: "Any time", whenAr: "أي وقت", minutes: 2, colorValue: 0xFFB04A6E, iconName: "favorite", isFree: true),
  HabitCard(id: "hab22", titleEn: "One kind contact", titleAr: "تواصل لطيف واحد", bodyEn: "Message or call one trusted person today.", bodyAr: "راسلي أو اتصلي بشخص موثوق واحد اليوم.", whenEn: "Daytime", whenAr: "النهار", minutes: 5, colorValue: 0xFFB04A6E, iconName: "favorite", isFree: false),
  HabitCard(id: "hab23", titleEn: "Small pleasant thing", titleAr: "شيء صغير ممتع", bodyEn: "Plan one small pleasure, even on flat days.", bodyAr: "خططي متعة صغيرة واحدة، حتى في أيام باهتة.", whenEn: "Any time", whenAr: "أي وقت", minutes: 10, colorValue: 0xFFB04A6E, iconName: "favorite", isFree: true),
  HabitCard(id: "hab24", titleEn: "Evening shutdown", titleAr: "إغلاق مسائي", bodyEn: "Write tomorrow top 3, then dim lights.", bodyAr: "اكتبي أهم 3 للغد، ثم خففي الأضواء.", whenEn: "Evening", whenAr: "المساء", minutes: 5, colorValue: 0xFF5B4A8A, iconName: "bedtime", isFree: true),
  HabitCard(id: "hab25", titleEn: "Spare set by bed", titleAr: "طقم احتياطي قرب السرير", bodyEn: "Night clothes and towel ready before sleep.", bodyAr: "ملابس نوم ومنشفة جاهزة قبل النوم.", whenEn: "Evening", whenAr: "المساء", minutes: 2, colorValue: 0xFF3D4E8A, iconName: "nights_stay", isFree: false),
  HabitCard(id: "hab26", titleEn: "Score the day", titleAr: "قيّمي اليوم", bodyEn: "Score sleep, mood, flashes and energy 1 to 5.", bodyAr: "قيّمي النوم والمزاج والهبات والطاقة من 1 إلى 5.", whenEn: "Evening", whenAr: "المساء", minutes: 2, colorValue: 0xFF31597F, iconName: "checklist", isFree: true),
  HabitCard(id: "hab27", titleEn: "Weekly review", titleAr: "مراجعة أسبوعية", bodyEn: "Ten minutes: what helped, one next test.", bodyAr: "عشر دقائق: ما ساعد واختبار تالٍ واحد.", whenEn: "Weekly", whenAr: "أسبوعياً", minutes: 10, colorValue: 0xFF2E7D5B, iconName: "checklist", isFree: true),
  HabitCard(id: "hab28", titleEn: "Strength session", titleAr: "جلسة قوة", bodyEn: "Whole-body resistance, slow and controlled.", bodyAr: "مقاومة كامل جسم، ببطء وتحكم.", whenEn: "Weekly", whenAr: "أسبوعياً", minutes: 20, colorValue: 0xFF7A6A2F, iconName: "fitness_center", isFree: false),
  HabitCard(id: "hab29", titleEn: "Balance practice", titleAr: "تدريب توازن", bodyEn: "Stand on one leg near support, both sides.", bodyAr: "قفي على ساق واحدة قرب دعم، الجهتين.", whenEn: "Any time", whenAr: "أي وقت", minutes: 3, colorValue: 0xFF4A7A5B, iconName: "directions_walk", isFree: true),
  HabitCard(id: "hab30", titleEn: "Early lighter dinner", titleAr: "عشاء أبكر وأخف", bodyEn: "Finish dinner earlier; note night sweats.", bodyAr: "أنهي العشاء أبكر؛ سجّلي العرق الليلي.", whenEn: "Evening", whenAr: "المساء", minutes: 5, colorValue: 0xFF3D4E8A, iconName: "restaurant", isFree: false),
];

// ---------------------------------------------------------------------------
// Counts and lookups
// ---------------------------------------------------------------------------

int get richCategoryCount => richCategories.length;

int get richTopicCount =>
    richCategories.fold(0, (sum, category) => sum + category.topics.length);

int get richFreeTopicCount => richCategories.fold(
      0,
      (sum, category) => sum + category.freeTopicCount,
    );

int get richProTopicCount => richTopicCount - richFreeTopicCount;

int get richBlockCount => richCategories.fold(
      0,
      (sum, category) =>
          sum +
          category.topics.fold(0, (topicSum, topic) => topicSum + topic.blocks.length),
    );

int get doctorQuestionCount => doctorQuestions.length;
int get richFaqCount => richFaqs.length;
int get richMythCount => richFaqs.where((faq) => faq.isMyth).length;
int get checklistCount => richChecklists.length;
int get habitCardCount => habitCards.length;

int get richTotalItemCount =>
    richTopicCount +
    doctorQuestionCount +
    richFaqCount +
    checklistCount +
    habitCardCount;

/// All topics flattened, in category order.
List<RichTopic> get allRichTopics =>
    [for (final category in richCategories) ...category.topics];

/// Topics of one category by id, or an empty list if unknown.
List<RichTopic> topicsForCategory(String categoryId) {
  for (final category in richCategories) {
    if (category.id == categoryId) return category.topics;
  }
  return const [];
}

/// One topic by id, or null if unknown.
RichTopic? richTopicById(String topicId) {
  for (final category in richCategories) {
    for (final topic in category.topics) {
      if (topic.id == topicId) return topic;
    }
  }
  return null;
}
