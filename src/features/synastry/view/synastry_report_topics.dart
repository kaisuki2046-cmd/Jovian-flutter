part of 'synastry_report_overview.dart';

typedef _Topic = ({String title, IconData icon, String preview, String detail});

typedef _Guide = ({
  String headline,
  String intro,
  List<_Topic> topics,
  List<String> strengths,
  List<String> frictions,
  String loop,
  String reset,
  List<String> questions,
});

const _guides = <SynastryRelationship, _Guide>{
  SynastryRelationship.romance: (
    headline: '两个人的相处地图',
    intro: '从心动到日常，看看彼此怎样表达在意、建立信任，并一起安排未来。',
    topics: [
      (
        title: '情绪连接',
        icon: Icons.favorite_border_rounded,
        preview: '被理解的方式',
        detail: '聊聊压力大时更想被陪伴、被倾听，还是先独处。把「我需要什么」说清楚，有助于建立情绪安全感。',
      ),
      (
        title: '浪漫吸引',
        icon: Icons.auto_awesome_rounded,
        preview: '心动与爱的表达',
        detail: '回想最初被对方吸引的时刻，再交换各自最有感的表达方式，例如陪伴、赞美或一件具体的小事。',
      ),
      (
        title: '沟通与信任',
        icon: Icons.forum_outlined,
        preview: '冲突修复与边界',
        detail: '谈谈回复消息、私人空间和社交边界。出现吃醋或误解时，先讲自己观察到的事实，再讲感受和期待。',
      ),
      (
        title: '长期相处',
        icon: Icons.spa_outlined,
        preview: '生活节奏与成长',
        detail: '把独处、家务、预算和未来计划放到同一次谈话里，各选一项想共同承担的事，也各留一项个人空间。',
      ),
    ],
    strengths: ['把让自己感觉被爱的小事告诉对方。', '为共同生活保留固定的相处时间和个人空间。'],
    frictions: ['双方对联系频率的期待可能不同，忙碌前可以打个招呼。', '很难从一句「没事」判断真实需要，可以多问一次。'],
    loop: '一方想马上谈 → 另一方想先缓缓 → 双方更难说出真正的需要',
    reset: '先约一个回来继续聊的时间，再轮流说感受。听完先复述一句，确认彼此听到的是同一件事。',
    questions: ['哪些小事会让你感觉被在意？', '我们意见不同时，怎么暂停会让你安心？'],
  ),
  SynastryRelationship.friendship: (
    headline: '朋友之间的相处地图',
    intro: '从聊天、共同兴趣与日常支持出发，找到双方都舒服的联络方式。',
    topics: [
      (
        title: '交流默契',
        icon: Icons.forum_outlined,
        preview: '聊天与回应节奏',
        detail: '看看彼此偏爱即兴分享、认真长聊，还是有事才联系。碰到回覆不及时，可以直接约一个方便的时间。',
      ),
      (
        title: '兴趣共鸣',
        icon: Icons.auto_awesome_rounded,
        preview: '一起做喜欢的事',
        detail: '分别选一项想一起做的事，再选一项想请对方带你尝试的活动。相同兴趣和互相好奇都能带来新的话题。',
      ),
      (
        title: '支持与边界',
        icon: Icons.volunteer_activism_outlined,
        preview: '帮忙、保密和分寸',
        detail: '倾诉时先说想听建议还是只想有人听。遇到借钱、代办、分享私事等情境，给对方明确答应或拒绝的空间。',
      ),
      (
        title: '友情维护',
        icon: Icons.spa_outlined,
        preview: '忙碌时也能重连',
        detail: '试试约定低压力的联系节奏。面对比较或竞争，可以各自说出近期目标，找出一件能相互支持的小事。',
      ),
    ],
    strengths: ['留一件两个人都愿意主动约的共同活动。', '把对方曾经有效帮到你的方式说出来。'],
    frictions: ['回消息的习惯有差异时，容易误会对方的态度。', '借物、借钱和分享私事前，最好先得到明确同意。'],
    loop: '联系变少 → 各自猜测原因 → 双方都在等对方先开口',
    reset: '发一条压力小的邀约，给两个时间选项，也让对方可以另外提议。',
    questions: ['你喜欢怎样维持一段不常见面的友谊？', '遇到难题时，你希望我怎么支持你？'],
  ),
  SynastryRelationship.family: (
    headline: '家人之间的相处地图',
    intro: '从家里的期待、照顾与决定说起，给关心留出能让双方接受的表达方式。',
    topics: [
      (
        title: '情绪理解',
        icon: Icons.favorite_border_rounded,
        preview: '听见关心背后的需要',
        detail: '区分关心、担心和委屈三个感受。谈到父母、子女或手足的难处，先听完整一遍，再问对方需要何种支持。',
      ),
      (
        title: '沟通方式',
        icon: Icons.forum_outlined,
        preview: '从提醒走到商量',
        detail: '提到生活习惯或价值观时，试着提出一条具体请求。重大决定由当事人先说想法，其他家人随后提出可以提供的协助。',
      ),
      (
        title: '期待与边界',
        icon: Icons.shield_outlined,
        preview: '个人选择与家庭责任',
        detail: '把照顾、居住和家用分开商量，确定谁能参与什么决定、谁愿意做哪些事，也留出各自的隐私和休息时间。',
      ),
      (
        title: '支持与修复',
        icon: Icons.volunteer_activism_outlined,
        preview: '照顾分工与争执收尾',
        detail: '照顾压力大时列出可以轮换和需要外援的任务。争执平息后，约好下一次遇到同样的事各自能做的一步。',
      ),
    ],
    strengths: ['把家人熟悉和方便做的事纳入照顾分工。', '提前约定怎样求助，让需要更容易被听见。'],
    frictions: ['涉及私人选择时，同一句关心可能被听成催促。', '固定由一个人处理家务与照顾，久了容易累积压力。'],
    loop: '担心对方 → 反复提醒 → 对方减少回应 → 家人更担心',
    reset: '先问对方愿不愿意聊，再说明你担心的具体事，给他保留挑选做法的空间。',
    questions: ['关于家里的哪件事，你希望有更多决定权？', '下次需要照顾或帮忙时，怎样分工最轻松？'],
  ),
  SynastryRelationship.collaboration: (
    headline: '一起做事的协作地图',
    intro: '从目标、能力分工和决策节奏出发，把合作中的默契和风险摆到桌面上。',
    topics: [
      (
        title: '目标一致',
        icon: Icons.track_changes_rounded,
        preview: '把成功标准说清楚',
        detail: '各写下最重要的交付结果、时间和质量底线。先比较方向是否一致，再为优先级不同的部分设一个取舍规则。',
      ),
      (
        title: '能力互补',
        icon: Icons.extension_outlined,
        preview: '谁擅长什么、资源如何共享',
        detail: '列出彼此已有的技能、时间和资源，明确各自能承诺的部分，并为关键工作留好交接说明。',
      ),
      (
        title: '执行协作',
        icon: Icons.handshake_outlined,
        preview: '分工、决策与复盘',
        detail: '约定谁提出方案、谁确认、多久同步一次。意见不同时可以先试一个可撤回的小方案，带结果回来讨论。',
      ),
      (
        title: '财务与风险',
        icon: Icons.tune_rounded,
        preview: '预算、收益和退出规则',
        detail: '先谈投入上限、报销责任、分配方式和退出条件。大额决策留书面记录，并清楚写出需要哪些人确认。',
      ),
    ],
    strengths: ['优先用双方都能发挥长处的小任务试合作。', '把资源和责任写成一页，方便之后复盘。'],
    frictions: ['对「做完」理解不同，可能在临近交付时才出现分歧。', '口头承诺的支出和收益，最好在行动前写明。'],
    loop: '目标没对齐 → 各自按理解推进 → 临近交付相互返工',
    reset: '缩小本轮交付范围，写下三项验收条件，只指定一位确认最终版本的人。',
    questions: ['如果时间只够做好一件事，我们先保什么？', '哪类支出或变更必须由我们一起确认？'],
  ),
};
