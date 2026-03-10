import 'dart:io';

// テンプレートのリポジトリ名（置換元）
const String oldName = 'fvm_skeleton_template';

// 除外するディレクトリ（処理速度向上と破壊防止）
const List<String> excludeDirs = [
  '.git',
  '.dart_tool',
  'build',
  '.idea',
  '.vscode',
  'macos/Flutter/ephemeral',
  'ios/Pods',
];

void main(List<String> args) {
  if (args.isEmpty) {
    print('❌ エラー: 新しいプロジェクト名を指定してください。');
    print('💡 使い方: dart run scripts/rename_project.dart <new_project_name>');
    exit(1);
  }

  final newName = args.first;
  print('🚀 [$oldName] を [$newName] に一括置換します...\n');

  final currentDir = Directory.current;

  // 1. ファイル内の文字列を置換
  int updatedFilesCount = 0;
  for (var entity in currentDir.listSync(recursive: true, followLinks: false)) {
    if (_shouldExclude(entity.path)) continue;

    if (entity is File) {
      try {
        // テキストファイルとして読み込み
        final content = entity.readAsStringSync();
        if (content.contains(oldName)) {
          final newContent = content.replaceAll(oldName, newName);
          entity.writeAsStringSync(newContent);
          print('📝 更新: ${entity.path}');
          updatedFilesCount++;
        }
      } catch (e) {
        // バイナリファイル（画像など）は読み込みエラーになるのでスキップ
        continue;
      }
    }
  }

  // 2. ディレクトリ名（Androidのパッケージパスなど）をリネーム
  // 深い階層から順にリネームするためにパス長で降順ソート
  final dirsToRename = <Directory>[];
  for (var entity in currentDir.listSync(recursive: true)) {
    if (_shouldExclude(entity.path)) continue;
    if (entity is Directory && entity.path.endsWith(oldName)) {
      dirsToRename.add(entity);
    }
  }

  dirsToRename.sort((a, b) => b.path.length.compareTo(a.path.length));

  int renamedDirsCount = 0;
  for (var d in dirsToRename) {
    final parentPath = d.parent.path;
    final newPath = '$parentPath${Platform.pathSeparator}$newName';
    d.renameSync(newPath);
    print('📁 リネーム: ${d.path} -> $newPath');
    renamedDirsCount++;
  }

  print('\n🎉 完了しました！');
  print('   - 更新したファイル: $updatedFilesCount 件');
  print('   - リネームしたディレクトリ: $renamedDirsCount 件');
  print('\n💡 次のアクション: `flutter clean` と `flutter pub get` を実行して環境を整えてください。');
}

// 除外ディレクトリに含まれているか判定
bool _shouldExclude(String path) {
  final normalizedPath = path.replaceAll('\\', '/');
  for (var exclude in excludeDirs) {
    if (normalizedPath.contains('/$exclude/') ||
        normalizedPath.endsWith('/$exclude')) {
      return true;
    }
  }
  return false;
}
