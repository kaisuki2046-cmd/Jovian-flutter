import 'dart:math' show Random;

import 'package:jovian_divination/jovian_divination.dart';

/// Stable local data for comparing report layouts. No account, gateway or store.
OnlineReading offlineReportSample() {
  final snapshot = GuideRitual(
    question: '【示例】这周和朋友的旅行能顺利成行吗？',
    focus: '出行安排',
    automatic: true,
    now: () => DateTime.utc(2026, 12, 16, 4),
    random: Random(5).nextDouble,
  ).snapshot;
  return OnlineReading(
    snapshot,
    report: parseProReport(const {
      'tarot': [
        {
          'text': '两个人都想出发，准备工作却落在了一个人身上。**先把分工说清楚**，你就不用一边查车票，一边猜对方的预算。',
          'detail': '星币六逆位提醒你留意彼此投入的差异。',
        },
        {
          'text': '你手里的信息已经够用了。把收藏的路线缩减到两条，让朋友从中选一条，比继续转发攻略更容易得到答复。',
          'detail': '魔术师正位指向整合手边已有的资源。',
        },
        {
          'text': '临近周末，出发时间可能还会调整。给第一天的安排留点余地，晚到一小时也能从容吃上晚饭。',
          'detail': '星币二正位强调在变化中保持弹性。',
        },
        {
          'text':
              '综述 · 这趟旅行有机会成行，关键在于两个人能否敲定同一个时间。行动建议 · 今晚先确认出发时间和预算，再分头订车票和住处。',
        },
      ],
      'liuyao': [
        {
          'text': '本卦 · 行程已有轮廓。两个人都想去海边，待定的是周五晚上走，还是周六一早走。',
          'detail': '把各自最早能出门的时间写下来，再加上到车站的路程，就能排除赶不上的车次。',
        },
        {
          'text': '世应 · 双方的顾虑不同。你想多玩半天，朋友更希望少请假，先问清哪一项最难调整。',
          'detail': '可以分别列出一个必须保留的安排。先满足这两项，再选择沿途的景点。',
        },
        {
          'text': '变卦 · 时间一旦确定，后续安排会更顺。周五赶不上末班车，也可以把第一晚的住宿费留给第二天。',
          'detail': '把两套方案的交通和住宿费用放在一起，对比起来会更直观。',
        },
        {'text': '综述 · 目前最容易拖慢进度的是时间还没定。行动建议 · 先约好最晚答复的时间，再确认是否需要多住一晚。'},
      ],
      'meihua': [
        {
          'text': '本卦与体用 · 你更愿意主动安排行程。出发前，先听听朋友最期待的那一件事。',
          'detail': '有人想看日出，有人更喜欢沿着海边散步。把共同期待放在行程前面。',
        },
        {
          'text': '互卦 · 途中衔接值得留意。若换乘时间太短，带着行李赶路会让两个人都感到疲惫。',
          'detail': '把车站到民宿之间的路程也算进去，给寄存行李和吃饭留出时间。',
        },
        {
          'text': '变卦 · 行程越简单，越容易按时出发。留半天自由活动，临时想去的小店也能顺路看看。',
          'detail': '可以准备一条雨天路线，遇到天气变化时，把户外活动换成室内展览。',
        },
        {'text': '综述 · 这趟旅行适合放慢节奏。行动建议 · 每天只提前约好一个主要去处，其他安排到当地再决定。'},
      ],
    }, allowLegacy: false),
  );
}
