import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const MyApp());
}

//=========================================================================

/// 簡易カラー定数（本番アプリの ColorConstants の代わり）
class ColorConstants {
  static const Color brightPink = Color(0xFFFF6DA8);
}

//=========================================================================

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Growth Album Sample',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: ColorConstants.brightPink,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: ColorConstants.brightPink,
          elevation: 0,
        ),
      ),
      home: const HomePage(),
    );
  }
}

//=========================================================================
///
/// ホーム画面
/// ・複数枚選択 → 並べ替え → トリミング結果を受け取って表示
/// ・一度選択済みなら「写真を並び替える」「保存(ダミー)」ボタンも表示
///
class HomePage extends HookWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // 並べ替え & トリミング後の結果を保持する
    final ValueNotifier<List<PreviewImage>> selectedImages = useState<List<PreviewImage>>(<PreviewImage>[]);

    // 新規にギャラリーから選択する
    Future<void> pickImages() async {
      final ImagePicker picker = ImagePicker();

      // ★ 複数枚選択
      final List<XFile> files = await picker.pickMultiImage();
      if (files.isEmpty) {
        return;
      }

      // XFile から PreviewImage リストに変換
      final List<PreviewImage> initialImages = <PreviewImage>[
        for (int i = 0; i < files.length; i++)
          PreviewImage(
            id: files[i].path, // path を ID として利用
            image: FileImage(File(files[i].path)),
            isCurrent: i == 0,
          ),
      ];

      // 並べ替え ＆ トリミング画面へ
      final List<PreviewImage>? result =
          await Navigator.of(
            // ignore: use_build_context_synchronously
            context,
          ).push<List<PreviewImage>>(
            MaterialPageRoute(builder: (_) => GrowthAlbumPhotoPreviewPage(initialImages: initialImages)),
          );

      // 返ってきた結果（並べ替え後のリスト）を保持
      if (result != null && result.isNotEmpty) {
        selectedImages.value = result;
      }
    }

    // 既に選択済みの画像を、そのまま対象にして並び替え・トリミングし直す
    Future<void> reorderCurrentImages() async {
      if (selectedImages.value.isEmpty) {
        return;
      }

      final List<PreviewImage> initialImages = List<PreviewImage>.from(selectedImages.value);

      final List<PreviewImage>? result =
          await Navigator.of(
            // ignore: use_build_context_synchronously
            context,
          ).push<List<PreviewImage>>(
            MaterialPageRoute(builder: (_) => GrowthAlbumPhotoPreviewPage(initialImages: initialImages)),
          );

      if (result != null && result.isNotEmpty) {
        selectedImages.value = result;
      }
    }

    // ★ 保存ダミー：画像パス一覧をダイアログに表示
    Future<void> saveImagesDummy() async {
      if (selectedImages.value.isEmpty) {
        await showDialog<void>(
          context: context,
          builder: (BuildContext context) => AlertDialog(
            title: const Text('保存対象の画像'),
            content: const Text('まだ画像が選択されていません'),
            actions: <Widget>[TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
          ),
        );
        return;
      }

      final List<String> paths = selectedImages.value.map((PreviewImage e) => e.id).toList();

      await showDialog<void>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          title: const Text('保存対象の画像パス（ダミー）'),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (int i = 0; i < paths.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text('[$i] ${paths[i]}', style: const TextStyle(fontSize: 12)),
                    ),
                ],
              ),
            ),
          ),
          actions: <Widget>[TextButton(onPressed: () => Navigator.pop(context), child: const Text('閉じる'))],
        ),
      );
    }

    final bool hasSelected = selectedImages.value.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '複数画像トリミングサンプル',
          style: TextStyle(color: ColorConstants.brightPink, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: <Widget>[
            // 常に出ている「新規選択」ボタン
            Center(
              child: ElevatedButton(
                onPressed: pickImages,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorConstants.brightPink,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('ギャラリーから複数枚の写真を選ぶ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),

            const SizedBox(height: 8),

            // 一度でも選択されていたら「写真を並び替える」「保存」ボタンを表示
            if (hasSelected) ...<Widget>[
              Center(
                child: OutlinedButton(
                  onPressed: reorderCurrentImages,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: ColorConstants.brightPink),
                    foregroundColor: ColorConstants.brightPink,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('写真を並び替える', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: ElevatedButton(
                  onPressed: saveImagesDummy,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: ColorConstants.brightPink,
                    side: const BorderSide(color: ColorConstants.brightPink),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('選択した画像を保存（ダミー）', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],

            const SizedBox(height: 16),

            Expanded(
              child: selectedImages.value.isEmpty
                  ? const Center(child: Text('まだ写真が選択されていません', style: TextStyle(fontSize: 14)))
                  : GridView.builder(
                      itemCount: selectedImages.value.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemBuilder: (BuildContext context, int index) {
                        final PreviewImage item = selectedImages.value[index];
                        return LayoutBuilder(
                          builder: (BuildContext context, BoxConstraints constraints) {
                            final double size = constraints.maxWidth; // 正方形
                            final Offset displayOffset = Offset(item.offset.dx * size, item.offset.dy * size);

                            return ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Stack(
                                fit: StackFit.expand,
                                children: <Widget>[
                                  Transform.translate(
                                    offset: displayOffset,
                                    child: Transform.scale(
                                      scale: item.scale,
                                      child: Image(image: item.image, fit: BoxFit.cover),
                                    ),
                                  ),
                                  if (item.isCurrent)
                                    Align(
                                      alignment: Alignment.topRight,
                                      child: Container(
                                        margin: const EdgeInsets.all(4),
                                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.black54,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text('今', style: TextStyle(color: Colors.white, fontSize: 10)),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

//=========================================================================

/// 写真プレビュー画面
///
/// - initialImages（PreviewImage のリスト）を元に表示
/// - 並べ替え可能（ReorderableListView）
/// - 1 枚をタップするとトリミング画面へ遷移
/// - 上の「完了」ボタン or AppBar 戻る で並べ替え結果を Home に返す
class GrowthAlbumPhotoPreviewPage extends HookWidget {
  /// Constructor
  const GrowthAlbumPhotoPreviewPage({required this.initialImages, super.key});

  /// 初期表示する画像たち（新規選択 or 既存）
  final List<PreviewImage> initialImages;

  @override
  Widget build(BuildContext context) {
    final MediaQueryData mediaQuery = MediaQuery.of(context);
    final double screenWidth = mediaQuery.size.width;

    final double previewWidth = screenWidth * 0.8;
    final double previewHeight = previewWidth;

    /// プレビュー用リスト（状態）
    final ValueNotifier<List<PreviewImage>> imagesState = useState<List<PreviewImage>>(<PreviewImage>[
      ...initialImages,
    ]);

    final List<PreviewImage> images = imagesState.value;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: ColorConstants.brightPink, size: 20),
          // ★ ポイント：空リストではなく「今の状態」を返す
          onPressed: () => Navigator.pop(context, imagesState.value),
        ),
        title: const Text(
          '写真・動画を確認する',
          style: TextStyle(color: ColorConstants.brightPink, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: GestureDetector(
                onTap: () {
                  // ★ 並び替え＆トリミング結果を Home に返す
                  Navigator.pop(context, imagesState.value);
                },
                child: Container(
                  height: 30,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(color: ColorConstants.brightPink, borderRadius: BorderRadius.circular(16)),
                  alignment: Alignment.center,
                  child: const Text(
                    '完了',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          // ★ 上部をすべて ReorderableListView に使う
          Expanded(
            child: Center(
              child: ReorderableListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                itemCount: images.length,
                buildDefaultDragHandles: false,
                onReorder: (int oldIndex, int newIndex) {
                  if (newIndex > oldIndex) {
                    newIndex -= 1;
                  }
                  final List<PreviewImage> updated = List<PreviewImage>.from(imagesState.value);
                  final PreviewImage item = updated.removeAt(oldIndex);
                  updated.insert(newIndex, item);
                  imagesState.value = updated;
                },
                itemBuilder: (BuildContext context, int index) {
                  final PreviewImage item = images[index];

                  final Offset displayOffset = Offset(item.offset.dx * previewWidth, item.offset.dy * previewWidth);

                  return ReorderableDragStartListener(
                    key: ValueKey<String>(item.id),
                    index: index,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          GestureDetector(
                            onTap: () async {
                              final NavigatorState navigator = Navigator.of(context);

                              final PreviewImage? result = await navigator.push<PreviewImage>(
                                MaterialPageRoute(builder: (_) => GrowthAlbumPhotoCropPage(image: item)),
                              );

                              if (result == null) {
                                return;
                              }

                              imagesState.value = <PreviewImage>[
                                for (final PreviewImage e in imagesState.value)
                                  if (e.id == item.id) result.copyWith(isCurrent: e.isCurrent) else e,
                              ];
                            },
                            onLongPress: () {
                              // 長押しした画像を「今の画像」にする例
                              imagesState.value = <PreviewImage>[
                                for (final PreviewImage e in imagesState.value) e.copyWith(isCurrent: e.id == item.id),
                              ];
                            },
                            child: Container(
                              width: previewWidth,
                              height: previewHeight,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: item.isCurrent ? ColorConstants.brightPink : Colors.transparent,
                                  width: 2,
                                ),
                                color: Colors.black12,
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Transform.translate(
                                offset: displayOffset,
                                child: Transform.scale(
                                  scale: item.scale,
                                  child: Image(image: item.image, fit: BoxFit.cover),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (item.isCurrent)
                            const Text(
                              '今の画像',
                              style: TextStyle(
                                color: ColorConstants.brightPink,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          else
                            const SizedBox(height: 16),
                          const SizedBox(height: 4),
                          const Icon(Icons.drag_handle, size: 20, color: Colors.grey),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Center(
              child: GestureDetector(
                onTap: () {
                  // 「今の画像」だけを削除した結果を返す例
                  final List<PreviewImage> withoutCurrent = <PreviewImage>[
                    for (final PreviewImage e in imagesState.value)
                      if (!e.isCurrent) e,
                  ];

                  Navigator.pop(context, withoutCurrent);
                },
                child: IntrinsicWidth(
                  child: Container(
                    height: 30,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: ColorConstants.brightPink,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'この写真を削除する（今の画像）',
                      style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

//=========================================================================

/// トリミング画面
///
/// - ピンチで拡大縮小（ズーム）
/// - ドラッグでパン
/// - スライダーでズーム量調整
/// offset は「トリミング枠に対する割合（0〜1）」で保存する
class GrowthAlbumPhotoCropPage extends HookWidget {
  const GrowthAlbumPhotoCropPage({required this.image, super.key});

  final PreviewImage image;

  @override
  Widget build(BuildContext context) {
    final ValueNotifier<double> scale = useState<double>(image.scale);
    final ValueNotifier<Offset> offset = useState<Offset>(image.offset);
    final ObjectRef<double> baseScale = useRef<double>(image.scale);

    final double screenWidth = MediaQuery.of(context).size.width;
    final double cropSize = screenWidth * 0.8;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: ColorConstants.brightPink, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          '写真をトリミング',
          style: TextStyle(color: ColorConstants.brightPink, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: <Widget>[
          const SizedBox(height: 16),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: cropSize,
                height: cropSize,
                color: Colors.black,
                child: GestureDetector(
                  onScaleStart: (ScaleStartDetails details) {
                    baseScale.value = scale.value;
                  },
                  onScaleUpdate: (ScaleUpdateDetails details) {
                    // ズーム（そのまま値で保持）
                    final double newScale = (baseScale.value * details.scale).clamp(1.0, 3.0);
                    scale.value = newScale;

                    // パン → cropSize に対する割合で保持
                    final Offset delta = Offset(
                      details.focalPointDelta.dx / cropSize,
                      details.focalPointDelta.dy / cropSize,
                    );
                    offset.value = offset.value + delta;
                  },
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      Transform.translate(
                        offset: Offset(offset.value.dx * cropSize, offset.value.dy * cropSize),
                        child: Transform.scale(
                          scale: scale.value,
                          child: Image(image: image.image, fit: BoxFit.cover),
                        ),
                      ),
                      IgnorePointer(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white.withOpacity(0.8), width: 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: Colors.blue,
                inactiveTrackColor: Colors.grey,
                thumbColor: Colors.blue,
                overlayColor: Colors.blue.withOpacity(0.2),
              ),
              child: Slider(value: scale.value, min: 1, max: 3, onChanged: (double value) => scale.value = value),
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(left: 24, right: 24, bottom: 24),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: ColorConstants.brightPink),
                      foregroundColor: ColorConstants.brightPink,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('キャンセル'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final PreviewImage updated = image.copyWith(scale: scale.value, offset: offset.value);
                      Navigator.pop(context, updated);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorConstants.brightPink,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('決定'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

//=========================================================================

/// プレビューイメージ
///
/// offset は「トリミング枠のサイズに対する割合」で保存する（0 なら中央）
/// 実際の表示時にコンテナサイズを掛けてピクセルに変換する
class PreviewImage {
  const PreviewImage({
    required this.id,
    required this.image,
    this.isCurrent = false,
    this.scale = 1.0,
    this.offset = Offset.zero,
  });

  /// ID（パス or 固有ID）
  final String id;

  /// イメージ
  final ImageProvider image;

  /// 現在のものかどうか
  final bool isCurrent;

  /// トリミング用の拡大率
  final double scale;

  /// トリミング用のオフセット（コンテナサイズに対する割合）
  final Offset offset;

  PreviewImage copyWith({bool? isCurrent, double? scale, Offset? offset}) {
    return PreviewImage(
      id: id,
      image: image,
      isCurrent: isCurrent ?? this.isCurrent,
      scale: scale ?? this.scale,
      offset: offset ?? this.offset,
    );
  }
}
