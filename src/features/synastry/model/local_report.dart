import 'dart:math';

import 'local_art.dart';
import 'playful_sample.dart';

// All text is local. Words in the confirmed name select a scene; the photo
// seed keeps the same object and its punchlines together on reopening.
typedef _Bit = (String, String, String, String, String, String, String, String);
const _bits = <_Bit>[
  (
    '鼠标|mouse',
    '指哪打哪',
    '嫌疑右手',
    '你说今天绝不加班。',
    '它已经替你点了「收到」。',
    '我没点头。\n我点的是叉。',
    '你手往右挪了两厘米，我俩的周末就没了。',
    '首席背锅侠',
  ),
  (
    '耳机|耳塞|airpod',
    '左右为难',
    '失踪人口',
    '你谈过最久的异地恋，',
    '左耳在包里，右耳在床底。',
    '我俩上次见面\n还是出厂。',
    '每次团聚还不到三秒，你就一手一个把我们分开了。',
    '寻亲办主任',
  ),
  (
    '键盘|keyboard',
    '已读乱回',
    '退格键',
    '你打了 387 个字的辞职信。',
    '它陪你删到只剩「好的」。',
    '下次生气，\n能用语音吗？',
    '全键盘只有退格键知道，你真正想说的那句有多长。',
    '撤回部部长',
  ),
  (
    '咖啡|拿铁|美式|espresso',
    '借命文学',
    '续命现场',
    '你花 18 块买它的命。',
    '它上完早班，你还在加载。',
    '请问工资，\n咱俩怎么分？',
    '早上它负责把你叫醒，晚上它负责确认你还醒着。一天打两份工。',
    '灵魂唤醒师',
  ),
  (
    '奶茶|果茶|珍珠',
    '吸力过人',
    '在逃珍珠',
    '你说已经喝饱了。',
    '最后一颗珍珠听了，没敢动。',
    '我在左边。\n另一个左边！',
    '你把吸管插回去七次。隔壁以为你在杯里找钻戒。',
    '捞珠队队长',
  ),
  (
    '水瓶|杯|瓶|水壶|保温|饮料|可乐',
    '杯水车薪',
    '水位证人',
    '早上你给它接满了水。',
    '晚上它一口没少，陪你走了一万步。',
    '你是带我来\n看风景的吗？',
    '今天你们唯一一次嘴对嘴，是你试了一下烫不烫。',
    '随身水库',
  ),
  (
    '手机|电话|iphone',
    '机不可失',
    '在你手上',
    '你开着手电筒找了 8 分钟手机。',
    '它照亮了每个角落，除了自己。',
    '报个警吧。\n用我打。',
    '它很想提醒你，找手机时能不能先看一眼负责照明的设备。',
    '失物招领员',
  ),
  (
    '充电|电源|插头|数据线',
    '来电关系',
    '接触不良',
    '你俩最亲密的时候，',
    '它得以一个很屈辱的角度弯着。',
    '别动！\n刚刚有电了。',
    '你拿两本书和一个水杯固定住它，然后紧张地看着那个小闪电。',
    '续命工程师',
  ),
  (
    '电脑|笔记本电脑|屏幕|显示器',
    '互相待机',
    '休眠大师',
    '它 5 分钟没动就能休眠。',
    '你 5 分钟没动，领导就来问进度。',
    '我申请把\n休眠权给你。',
    '你一发呆，它就黑屏，顺便让你看看自己现在那张脸。',
    '带薪休眠官',
  ),
  (
    '枕头|被|床|毛毯',
    '卧底关系',
    '梦的甲方',
    '你白天想它想得要死。',
    '晚上躺在它身上想前同事那句话。',
    '你睡不睡？\n我先打个盹。',
    '它凌晨两点听完你对三年前那场争吵的完美反击，默默把凉的那面翻了上来。',
    '梦境保安',
  ),
  (
    '书|课本|本子|笔记本|文件',
    '书不相识',
    '常驻首页',
    '你俩的关系进展得很稳定。',
    '上个月第 3 页，这个月还是。',
    '书签在这里\n都落户了。',
    '你每次翻开它都觉得前情提要不够，于是再从第一页重新认识。',
    '首页钉子户',
  ),
  (
    '猫|狗|宠物|兔|玩偶|公仔|熊|娃娃',
    '主仆颠倒',
    '户主本人',
    '房租是你交的。',
    '但每次坐下前，你都得先问它。',
    '可以坐。\n别挤着我。',
    '它只占了沙发正中间一小块。剩下的两小块，你可以任选其一。',
    '房东本东',
  ),
  (
    '包|背囊|箱子',
    '包容万物',
    '次元入口',
    '你买它时说只放个手机。',
    '今天从里面掏出了去年的橘子。',
    '再找找。\n还有个冬天。',
    '你在门口找钥匙。它先交出了三支口红、两张小票和一把不属于你家的钥匙。',
    '物证管理员',
  ),
  (
    '伞|雨衣',
    '晴天霹雳',
    '天气预报',
    '你带它出门 26 次，全是晴天。',
    '今天你没带，气象局下班了。',
    '想要晴天？\n带我去。',
    '它孤零零地站在门后，听你隔着电话问同事有没有多一把伞。',
    '晴天调度员',
  ),
  (
    '镜|墨镜',
    '近在眼前',
    '头顶住户',
    '你找它找得满头大汗。',
    '它在你头上，看完了全程。',
    '低头。\n我自己下来。',
    '你甚至从镜子前面路过了两次。第二次它已经懒得提醒你了。',
    '侦查员',
  ),
  (
    '口红|唇|粉底|化妆|香水|护肤|乳液',
    '一见种草',
    '正宫候选',
    '你跟它说这是最后一支。',
    '柜子里传来了一阵熟悉的笑声。',
    '别解释。\n隔壁跟我同色。',
    '你特意把它们都涂在手背上给朋友看。朋友看了半天，问你为什么涂了六次。',
    '显气色顾问',
  ),
  (
    '相机|camera',
    '拍案叫绝',
    '原片保管',
    '你说随便拍两张。',
    '它一口气憋到了内存不足。',
    '你眨眼那张\n被选上了。',
    '回家以后你挑了一个小时，最后发的是朋友抓拍你低头挑照片的那一张。',
    '出片总监',
  ),
  (
    '笔|文具|橡皮',
    '笔下留情',
    '签字代表',
    '你给它安排了考研计划。',
    '它目前只在快递单上签过字。',
    '写点正事吧。\n写个菜谱也行。',
    '它今天最忙的时候是开会，你在纸上用它画了一整排小狗。',
    '灵感代签人',
  ),
  (
    '香蕉|苹果|汉堡|零食|面包|饼干|蛋糕|巧克力|水果|披萨|糖|橙子|草莓',
    '命中注食',
    '饭后嘉宾',
    '你说自己已经撑到不行了。',
    '它一出现，胃里立刻加了把椅子。',
    '我排几号？\n前面还有谁？',
    '你先闻了闻，又说只尝一点，最后很认真地把包装里的碎屑倒进了嘴。',
    '加餐负责人',
  ),
  (
    '鞋|袜|拖鞋',
    '形影不离',
    '出走一只',
    '你俩明明一起回的家。',
    '第二天走的时候又少了一个。',
    '问过床底吗？\n那里有我家。',
    '你单脚跳遍了整间屋，终于在另一只脚旁边发现了它。',
    '出行调度员',
  ),
];
const _misc = <_Bit>[
  (
    '',
    '物以稀为贵',
    '常驻嘉宾',
    '你花了 40 分钟找它。',
    '找到以后，忘了要拿它干嘛。',
    '要不你先\n把我放回去？',
    '我一直在你刚才找过的地方。你妈来了以后，我才敢现身。',
    '捉迷藏冠军',
  ),
  (
    '',
    '物证确凿',
    '唯一目击',
    '你说你今天什么都没干。',
    '它说你把它挪了 17 次。',
    '忙吗？\n又给我搬家。',
    '你收拾桌子时把我从左边拿到了右边，拍完照又悄悄放回左边。',
    '搬迁办主任',
  ),
  (
    '',
    '占有欲强',
    '保留席位',
    '你说这次一定要断舍离。',
    '它被你从「扔掉」捡回了「再说」。',
    '再说区，\n有我的床位。',
    '你拿起我看了半天，郑重宣布「万一呢」。这个理由我已经用了三年。',
    '钉子户代表',
  ),
];

_Bit _scenario(String key, int seed) => _bits.firstWhere(
  (b) => b.$1.split('|').any(key.contains),
  orElse: () => _misc[seed % _misc.length],
);

// The history list can display the offered job without loading a drawing or
// rebuilding the entire report for each card.
List<PlayfulReply> _staffRoles(_Bit scene) => [
  (
    label: scene.$8,
    reply: scene.$6.replaceAll('\n', ''),
    stamp: '转正',
    footer: '工龄从拆封那天算起',
  ),
  (label: '带薪躺平官', reply: '谢谢。我已经在原地开始履职了。', stamp: '在岗', footer: '躺平也算全勤'),
  (label: '下班提醒员', reply: '第一条工作通知，麻烦你现在就下班。', stamp: '早退', footer: '今天先到这儿'),
];

PlayfulReply localStaffRole(String name, int seed, String? selected) {
  final roles = _staffRoles(_scenario(name.toLowerCase().trim(), seed));
  return roles.firstWhere(
    (r) => r.label == selected,
    orElse: () => roles.first,
  );
}

PlayfulSample localReport(
  String name,
  LocalDoodle art, {
  int? meterSeed,
  bool legacyMeters = false,
}) {
  final key = name.toLowerCase().trim();
  final bit = _scenario(key, art.seed);
  final (_, title, note, setup, punch, line, details, job) = bit;
  final roll = legacyMeters ? null : meterSeed ?? Random().nextInt(1 << 30);
  final random = Random(roll ?? art.seed);
  final labels = <List<String>>[
    ['形影不离', '出门惦记', '同框频率', '专属席位'],
    ['默契程度', '眼神交流', '彼此偏心', '互相拆台'],
    ['下班概率', '偷懒天分', '抢镜欲望', '失踪本领'],
  ];
  if (key.contains('伞')) labels[0].addAll(['雨天出勤', '晴天随行']);
  if (key.contains('猫') || key.contains('狗'))
    labels[2].addAll(['争宠指数', '霸座本领']);
  final meters = legacyMeters
      ? ['形影不离', '默契程度', '下班概率']
      : [for (final group in labels) group[random.nextInt(group.length)]];
  // Give each report a distinct profile. Each reading varies around the
  // same profile so switching answers still feels like the same pair.
  final anchors = List.generate(meters.length, (_) => 10 + random.nextInt(81));
  List<int> values(List<int> legacy) => legacyMeters
      ? legacy
      : [
          for (final anchor in anchors)
            (anchor + random.nextInt(27) - 13).clamp(1, 100),
        ];
  final n = 3 + art.seed % 6;
  final shortName = String.fromCharCodes(name.runes.take(8));
  return (
    meterSeed: roll,
    asset: '',
    drawing: art,
    note: note,
    chips: art.wide,
    partner: name,
    title: title,
    alt: '照片里的${name}说，',
    lines: [
      line,
      '拍完了吗？\n我快端不住了。',
      '你说随便拍。\n这是第 $n 张。',
      '我不叫东西。\n我有编制。',
      '今天表现好，\n我能转正吗？',
    ],
    meters: meters,
    outcomes: [
      (
        answer: '这就是我俩平常的样子',
        setup: setup,
        punch: punch,
        values: values([100, 91 + art.seed % 10, art.seed % 6]),
        sign: '月亮合金星',
        explain: details,
      ),
      (
        answer: '每天都在找，找到就忘了拿它干嘛',
        setup: '今天你找了它 $n 次。',
        punch: '它说「这也算被惦记吧。」',
        values: values([99, 72, 0]),
        sign: '水星落第十二宫',
        explain: '你翻过口袋、柜子和沙发缝，最后在你刚刚发给朋友的照片里看到了${shortName}。它一直在第一排。',
      ),
      (
        answer: '想换个新的，又一直舍不得',
        setup: '你偷偷看了 $n 个同款。',
        punch: '它偷偷又好用了三年。',
        values: values([100, 98, 1]),
        sign: '金星拱土星',
        explain: '每次你打开购物软件，$shortName 就突然变得特别争气。快递还没到，你已经开始给旧的安排退休住所。',
      ),
    ],
    other: '水星落第六宫',
    insight: '给别人介绍它时，你说「这是我的$shortName」。给它拍照时，你说「等一下，别动」。它真的没动。你对焦了三次。',
    advice: '下次再跟它说话，记得停两秒。它也许有意见，只是插不上嘴。',
    hook: '它递交了一份转正申请',
    cta: '签发',
    cardTitle: '搭子事务所',
    sheetTitle: '给它签发工牌',
    question: '每天都要随叫随到，我申请转正。工牌上能写「$job」吗？',
    again: '换个职位',
    souvenir: '工牌',
    replies: _staffRoles(bit),
  );
}
