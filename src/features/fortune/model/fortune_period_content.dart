import 'package:jovian_fortune/jovian_fortune.dart' show FortunePeriod;

typedef FortuneCopy = (String zh, String en);

typedef FortuneStage = ({
  FortuneCopy when,
  FortuneCopy focus,
  FortuneCopy detail,
});

const periodExampleLeads = <FortunePeriod, ({FortuneCopy headline, FortuneCopy reading})>{
  FortunePeriod.week: (
    headline: ('先理清分工，给周末留白。', 'Get aligned and keep the weekend open.'),
    reading: (
      '这周可以先把零散待办收进一张表，挑出需要别人配合的事。周中给重点任务留出整块时间，周末看一眼进度，留下一个空档。',
      'Gather loose tasks in one place and flag what needs coordination. Block time for the priority midweek, then review progress and keep part of the weekend open.',
    ),
  ),
  FortunePeriod.month: (
    headline: ('给这个月定一个看得见的成果。', 'Set one concrete outcome for the month.'),
    reading: (
      '先在日历上标出已有约定和截止日。把最重要的目标拆到月初、月中、月末三个节点，再定期检查进度。',
      'Mark existing commitments and deadlines on the calendar. Split your main goal into early, middle, and late-month checkpoints and check your progress along the way.',
    ),
  ),
  FortunePeriod.year: (
    headline: ('选一个长期方向，按季度推进。', 'Choose one direction and work in quarters.'),
    reading: (
      '先盘点能持续投入的时间和资源。给每个季度设一个可回顾的节点，年中判断哪些值得继续，年底整理想带到下一年的成果。',
      'Start with the time and resources you can sustain. Set one checkpoint per quarter, decide what to continue midyear, and capture what you want to carry forward.',
    ),
  ),
};

// Editorial planning prompts. These do not describe calculated transits,
// favorable dates, or a user's personal results.
const weeklyStages = <FortuneStage>[
  (
    when: ('周初', 'Early week'),
    focus: ('定优先级', 'Prioritize'),
    detail: (
      '从待办里挑一件必须做完的事，尽早确认需要谁配合。',
      'Pick one task that must be finished and confirm who needs to be involved.',
    ),
  ),
  (
    when: ('周中', 'Midweek'),
    focus: ('集中推进', 'Focus'),
    detail: (
      '留出一段不被打断的时间，推进最容易被杂事挤掉的任务。',
      'Block uninterrupted time for the task most likely to get crowded out.',
    ),
  ),
  (
    when: ('周末', 'Weekend'),
    focus: ('回顾和休息', 'Review and rest'),
    detail: (
      '记下实际进展，挑一件事留给下周，再空出一段时间休息。',
      'Note what moved forward, carry one task into next week, and make time to rest.',
    ),
  ),
];

const monthlyStages = <FortuneStage>[
  (
    when: ('月初', 'Early month'),
    focus: ('确定目标与日期', 'Set a goal and dates'),
    detail: (
      '先圈出账单、约定和截止日，再选一个月底前想完成的目标。',
      'Mark bills, commitments, and deadlines, then choose one goal for the end of the month.',
    ),
  ),
  (
    when: ('月中', 'Midmonth'),
    focus: ('核对进度', 'Check progress'),
    detail: (
      '看看手头的时间和资源够不够。需要改期或求助的事，这时就可以开口。',
      'Check whether you have the time and resources. Flag any schedule changes or requests for help now.',
    ),
  ),
  (
    when: ('月末', 'Month-end'),
    focus: ('收尾并安排下月', 'Close out and plan ahead'),
    detail: (
      '对照月初目标，记下已完成、还要继续和可以取消的安排。',
      'Review the original goal and note what is done, what carries forward, and what can be dropped.',
    ),
  ),
];

const annualStages = <FortuneStage>[
  (
    when: ('第一季度', 'Quarter 1'),
    focus: ('选定方向', 'Choose a direction'),
    detail: (
      '盘点时间、预算和已有积累，选出今年最值得投入的一个长期目标。',
      'Review your time, budget, and existing strengths, then choose one long-term goal for the year.',
    ),
  ),
  (
    when: ('第二季度', 'Quarter 2'),
    focus: ('做一次小尝试', 'Run a small trial'),
    detail: (
      '把目标做成一个周期短的小项目，看看实际反馈和投入是否合适。',
      'Turn the goal into a short project and check whether the feedback justifies the effort.',
    ),
  ),
  (
    when: ('第三季度', 'Quarter 3'),
    focus: ('调整投入', 'Rebalance your effort'),
    detail: (
      '检查上半年的做法，继续有效的部分，给变化较大的计划保留余地。',
      'Review the first half of the year, keep what worked, and leave room to adjust uncertain plans.',
    ),
  ),
  (
    when: ('第四季度', 'Quarter 4'),
    focus: ('收尾与复盘', 'Wrap up and review'),
    detail: (
      '整理成果和未完成事项，只挑出值得在下一年接着做的内容。',
      'Review outcomes and loose ends, and carry forward only what is worth continuing.',
    ),
  ),
];
