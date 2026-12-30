import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:highlight/highlight.dart' as hi;
import 'package:markdown/markdown.dart' as md;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_toast.dart';

/// Offline Markdown renderer with:
/// - GitHub-Flavored Markdown (headings, lists, tables, blockquotes, links)
/// - Real offline LaTeX math rendering (`$...$`, `$$...$$`, `\(...\)`, `\[...\]`)
/// - Syntax-highlighted fenced code blocks styled with `JetBrains Mono` + Copy button
/// - Graceful handling of unclosed code fences during token streaming
class MarkdownMessage extends StatelessWidget {
  const MarkdownMessage({
    super.key,
    required this.content,
    this.isStreaming = false,
  });

  final String content;
  final bool isStreaming;

  /// Temporarily closes an unclosed ``` fence while tokens are still streaming
  /// so code renders inside a styled code card instead of flickering plain text.
  static String normalizeStreamingMarkdown(String raw, bool isStreaming) {
    if (!isStreaming) return raw;
    final fences = RegExp(r'```').allMatches(raw).length;
    if (fences.isOdd) {
      return '$raw\n```';
    }
    return raw;
  }

  /// Normalizes LaTeX delimiters `\(...\)` and `\[...\]` into `$...$` / `$$...$$`
  /// so the inline/block math syntax parses both styles seamlessly.
  static String normalizeMathDelimiters(String input) {
    var out = input;
    out = out.replaceAllMapped(
      RegExp(r'\\\[([\s\S]+?)\\\]'),
      (m) => '\n\n\$\$\n${m.group(1)!.trim()}\n\$\$\n\n',
    );
    out = out.replaceAllMapped(
      RegExp(r'\\\(([\s\S]+?)\\\)'),
      (m) => '\$${m.group(1)!.trim()}\$',
    );
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final withCursor = isStreaming ? '$content ▍' : content;
    final display = normalizeStreamingMarkdown(
      normalizeMathDelimiters(withCursor),
      isStreaming,
    );

    final styleSheet = MarkdownStyleSheet(
      p: textTheme.bodyMedium?.copyWith(height: 1.55, color: p.text),
      h1: textTheme.headlineSmall?.copyWith(color: p.text, height: 1.3),
      h2: textTheme.titleMedium?.copyWith(
        fontSize: 18,
        color: p.text,
        height: 1.3,
      ),
      h3: textTheme.titleSmall?.copyWith(
        fontSize: 15,
        color: p.text,
        height: 1.35,
      ),
      h1Padding: const EdgeInsets.only(
        top: AppSpacing.md,
        bottom: AppSpacing.xs,
      ),
      h2Padding: const EdgeInsets.only(
        top: AppSpacing.md,
        bottom: AppSpacing.xs,
      ),
      h3Padding: const EdgeInsets.only(
        top: AppSpacing.sm,
        bottom: AppSpacing.xs,
      ),
      strong: textTheme.bodyMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: p.text,
      ),
      em: textTheme.bodyMedium?.copyWith(
        fontStyle: FontStyle.italic,
        color: p.text,
      ),
      del: textTheme.bodyMedium?.copyWith(
        decoration: TextDecoration.lineThrough,
        color: p.muted,
      ),
      listBullet: textTheme.bodyMedium?.copyWith(color: p.primary),
      listIndent: 18,
      blockSpacing: 10,
      blockquote: textTheme.bodyMedium?.copyWith(
        color: p.secondary,
        height: 1.5,
      ),
      blockquotePadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      blockquoteDecoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        border: Border(left: BorderSide(color: p.primary, width: 3)),
      ),
      code: AppTypography.mono(
        context,
        fontSize: 12.5,
        color: p.primary,
      ).copyWith(backgroundColor: p.elevated),
      codeblockDecoration: const BoxDecoration(),
      codeblockPadding: EdgeInsets.zero,
      horizontalRuleDecoration: BoxDecoration(
        border: Border(top: BorderSide(color: p.border)),
      ),
      tableHead: textTheme.labelMedium?.copyWith(
        color: p.text,
        fontWeight: FontWeight.w600,
      ),
      tableBody: textTheme.bodySmall?.copyWith(color: p.secondary),
      tableBorder: TableBorder.all(
        color: p.border,
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      tableCellsPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 6,
      ),
      tableHeadAlign: TextAlign.left,
      a: textTheme.bodyMedium?.copyWith(
        color: p.primary,
        decoration: TextDecoration.underline,
        decorationColor: p.primary,
      ),
    );

    return MarkdownBody(
      data: display,
      selectable: true,
      extensionSet: md.ExtensionSet(
        [...md.ExtensionSet.gitHubFlavored.blockSyntaxes, _BlockLatexSyntax()],
        [
          ...md.ExtensionSet.gitHubFlavored.inlineSyntaxes,
          _InlineLatexSyntax(),
        ],
      ),
      styleSheet: styleSheet,
      builders: {'pre': _CodeBlockBuilder(), 'latex': _LatexElementBuilder()},
    );
  }
}

class _BlockLatexSyntax extends md.BlockSyntax {
  @override
  RegExp get pattern => RegExp(r'^\s*\$\$\s*$');

  @override
  md.Node? parse(md.BlockParser parser) {
    final lines = <String>[];
    parser.advance(); // consume opening $$
    while (!parser.isDone) {
      final line = parser.current.content;
      if (RegExp(r'^\s*\$\$\s*$').hasMatch(line)) {
        parser.advance(); // consume closing $$
        break;
      }
      lines.add(line);
      parser.advance();
    }
    final expr = lines.join('\n').trim();
    final el = md.Element.text('latex', expr);
    el.attributes['display'] = 'block';
    return el;
  }
}

class _InlineLatexSyntax extends md.InlineSyntax {
  // Matches $$...$$ or $...$ (avoiding escaped \$ and plain prices like $100)
  _InlineLatexSyntax()
    : super(
        r'(?<!\\)\$\$(.+?)\$\$|(?<!\\)\$(?!\s)((?:\\.|[^$\n])+?)(?<!\s)\$(?!\d)',
      );

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final blockExpr = match.group(1);
    final inlineExpr = match.group(2);
    final expr = (blockExpr ?? inlineExpr ?? '').trim();
    if (expr.isEmpty) return false;
    final el = md.Element.text('latex', expr);
    if (blockExpr != null) {
      el.attributes['display'] = 'block';
    }
    parser.addNode(el);
    return true;
  }
}

class _LatexElementBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    final tex = element.textContent.trim();
    if (tex.isEmpty) return const SizedBox.shrink();
    final isBlock = element.attributes['display'] == 'block';
    return _LatexWidget(tex: tex, isBlock: isBlock);
  }
}

class _LatexWidget extends StatelessWidget {
  const _LatexWidget({required this.tex, required this.isBlock});
  final String tex;
  final bool isBlock;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final mathWidget = Math.tex(
      tex,
      mathStyle: isBlock ? MathStyle.display : MathStyle.text,
      textStyle: TextStyle(color: p.text, fontSize: isBlock ? 16 : 14.5),
      onErrorFallback: (_) => Text(
        tex,
        style: AppTypography.mono(context, fontSize: 12, color: p.primary),
      ),
    );

    if (!isBlock) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: mathWidget,
      );
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadii.mdBorder,
        border: Border.all(color: p.border),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Center(child: mathWidget),
      ),
    );
  }
}

class _CodeBlockBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    String? language;
    String code = element.textContent;

    if (element.children != null && element.children!.isNotEmpty) {
      final first = element.children!.first;
      if (first is md.Element && first.tag == 'code') {
        code = first.textContent;
        final cls = first.attributes['class'];
        if (cls != null && cls.startsWith('language-')) {
          language = cls.substring('language-'.length).trim();
        }
      }
    }

    if (code.endsWith('\n')) {
      code = code.substring(0, code.length - 1);
    }

    return _CodeBlockCard(code: code, language: language);
  }
}

class _CodeBlockCard extends StatefulWidget {
  const _CodeBlockCard({required this.code, this.language});

  final String code;
  final String? language;

  @override
  State<_CodeBlockCard> createState() => _CodeBlockCardState();
}

class _CodeBlockCardState extends State<_CodeBlockCard> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (!mounted) return;
    showAppToast(context, 'Code copied');
    setState(() => _copied = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _copied = false);
  }

  List<TextSpan> _buildHighlightedSpans(AppPalette p) {
    final baseStyle = AppTypography.mono(
      context,
      fontSize: 12.5,
      color: p.text,
    ).copyWith(height: 1.5);

    hi.Result parsed;
    try {
      final lang = widget.language?.toLowerCase();
      if (lang != null && lang.isNotEmpty) {
        parsed = hi.highlight.parse(widget.code, language: lang);
      } else {
        parsed = hi.highlight.parse(widget.code, autoDetection: true);
      }
    } catch (_) {
      return [TextSpan(text: widget.code, style: baseStyle)];
    }

    final theme = _warmTitaniumHighlightTheme(p);
    final spans = <TextSpan>[];

    void traverse(List<hi.Node>? nodes, TextStyle currentStyle) {
      if (nodes == null) return;
      for (final node in nodes) {
        if (node.value != null) {
          spans.add(TextSpan(text: node.value, style: currentStyle));
        } else if (node.children != null) {
          final nodeStyle = node.className != null
              ? (theme[node.className] ?? currentStyle)
              : currentStyle;
          traverse(node.children, nodeStyle);
        }
      }
    }

    traverse(parsed.nodes, baseStyle);
    return spans;
  }

  Map<String, TextStyle> _warmTitaniumHighlightTheme(AppPalette p) {
    TextStyle c(Color color, {FontWeight? weight, FontStyle? style}) =>
        TextStyle(color: color, fontWeight: weight, fontStyle: style);

    return {
      'keyword': c(p.primary, weight: FontWeight.w600),
      'built_in': c(p.info),
      'type': c(p.info),
      'class': c(p.info),
      'title': c(p.info, weight: FontWeight.w600),
      'string': c(p.success),
      'regexp': c(p.success),
      'symbol': c(p.success),
      'number': c(p.warning),
      'literal': c(p.warning),
      'attr': c(p.warning),
      'variable': c(p.text),
      'params': c(p.secondary),
      'comment': c(p.muted, style: FontStyle.italic),
      'quote': c(p.muted, style: FontStyle.italic),
      'meta': c(p.muted),
      'tag': c(p.primary),
      'name': c(p.primary),
      'selector-tag': c(p.primary),
      'deletion': c(p.error),
      'addition': c(p.success),
    };
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final label = (widget.language != null && widget.language!.isNotEmpty)
        ? widget.language!.toLowerCase()
        : 'code';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: p.elevated,
        borderRadius: AppRadii.mdBorder,
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadii.md - 1),
              ),
              border: Border(bottom: BorderSide(color: p.border)),
            ),
            child: Row(
              children: [
                Text(
                  label,
                  style: AppTypography.mono(
                    context,
                    fontSize: 11,
                    color: p.muted,
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: _copy,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _copied ? AppIcons.check : AppIcons.copy,
                          size: 13,
                          color: _copied ? p.success : p.secondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _copied ? 'Copied' : 'Copy',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: _copied ? p.success : p.secondary,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: SelectableText.rich(
              TextSpan(children: _buildHighlightedSpans(p)),
            ),
          ),
        ],
      ),
    );
  }
}
