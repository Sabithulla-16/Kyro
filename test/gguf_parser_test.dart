import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/services/discovery/gguf_parser.dart';
import 'package:localmind/services/discovery/hf_models.dart';

void main() {
  group('GgufParser', () {
    test('parses standard and IQ quantization variants', () {
      expect(
        GgufParser.parseQuantization('Llama-3.2-3B-Instruct-Q4_K_M.gguf'),
        'Q4_K_M',
      );
      expect(GgufParser.parseQuantization('Qwen2.5-7B-IQ4_XS.gguf'), 'IQ4_XS');
      expect(GgufParser.parseQuantization('model-f16.gguf'), 'F16');
      expect(GgufParser.parseQuantization('model-Q8_0.gguf'), 'Q8_0');
    });

    test('groups split GGUF shards into one variant and attaches mmproj', () {
      final files = [
        const HfRepoFile(
          path: 'Model-Q4_K_M-00001-of-00002.gguf',
          sizeBytes: 1000,
        ),
        const HfRepoFile(
          path: 'Model-Q4_K_M-00002-of-00002.gguf',
          sizeBytes: 1500,
        ),
        const HfRepoFile(path: 'mmproj-model-f16.gguf', sizeBytes: 600),
      ];

      final result = GgufParser.buildVariants(files);
      expect(result.projectors.length, 1);
      expect(result.variants.length, 1);
      expect(result.variants.first.isSplit, isTrue);
      expect(result.variants.first.files.length, 2);
      expect(result.variants.first.totalBytes, 2500);
      expect(result.variants.first.combinedBytes, 3100);
      expect(
        result.variants.first.projectorFile?.filename,
        'mmproj-model-f16.gguf',
      );
    });

    test('builds pinned revision download URL', () {
      final url = GgufParser.buildDownloadUrl(
        repoId: 'owner/repo-GGUF',
        revision: 'abc123def',
        filepath: 'quant/model Q4_K_M.gguf',
      );
      expect(
        url,
        'https://huggingface.co/owner/repo-GGUF/resolve/abc123def/quant/model%20Q4_K_M.gguf',
      );
    });

    test('parses parameter counts in B and M', () {
      expect(GgufParser.parseParamBillions('3.2B'), 3.2);
      expect(GgufParser.parseParamBillions('500M'), 0.5);
      expect(GgufParser.parseParamBillions('Unknown'), isNull);
    });
  });
}
