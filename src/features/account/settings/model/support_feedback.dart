enum SupportFeedbackKind {
  problem('problem', '功能问题'),
  suggestion('suggestion', '产品建议'),
  aiContent('ai_content', 'AI 内容投诉');

  const SupportFeedbackKind(this.wireValue, this.label);

  final String wireValue;
  final String label;
}

const supportFeedbackMaxLength = 600;
