// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reading_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$readingDataHash() => r'50a8d552b4717bee17143e5279c7cca641101c06';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// See also [readingData].
@ProviderFor(readingData)
const readingDataProvider = ReadingDataFamily();

/// See also [readingData].
class ReadingDataFamily extends Family<AsyncValue<ReadingPageData>> {
  /// See also [readingData].
  const ReadingDataFamily();

  /// See also [readingData].
  ReadingDataProvider call(int bookId, int chapterNum) {
    return ReadingDataProvider(bookId, chapterNum);
  }

  @override
  ReadingDataProvider getProviderOverride(
    covariant ReadingDataProvider provider,
  ) {
    return call(provider.bookId, provider.chapterNum);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'readingDataProvider';
}

/// See also [readingData].
class ReadingDataProvider extends AutoDisposeFutureProvider<ReadingPageData> {
  /// See also [readingData].
  ReadingDataProvider(int bookId, int chapterNum)
    : this._internal(
        (ref) => readingData(ref as ReadingDataRef, bookId, chapterNum),
        from: readingDataProvider,
        name: r'readingDataProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$readingDataHash,
        dependencies: ReadingDataFamily._dependencies,
        allTransitiveDependencies: ReadingDataFamily._allTransitiveDependencies,
        bookId: bookId,
        chapterNum: chapterNum,
      );

  ReadingDataProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.bookId,
    required this.chapterNum,
  }) : super.internal();

  final int bookId;
  final int chapterNum;

  @override
  Override overrideWith(
    FutureOr<ReadingPageData> Function(ReadingDataRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ReadingDataProvider._internal(
        (ref) => create(ref as ReadingDataRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        bookId: bookId,
        chapterNum: chapterNum,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<ReadingPageData> createElement() {
    return _ReadingDataProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ReadingDataProvider &&
        other.bookId == bookId &&
        other.chapterNum == chapterNum;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, bookId.hashCode);
    hash = _SystemHash.combine(hash, chapterNum.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ReadingDataRef on AutoDisposeFutureProviderRef<ReadingPageData> {
  /// The parameter `bookId` of this provider.
  int get bookId;

  /// The parameter `chapterNum` of this provider.
  int get chapterNum;
}

class _ReadingDataProviderElement
    extends AutoDisposeFutureProviderElement<ReadingPageData>
    with ReadingDataRef {
  _ReadingDataProviderElement(super.provider);

  @override
  int get bookId => (origin as ReadingDataProvider).bookId;
  @override
  int get chapterNum => (origin as ReadingDataProvider).chapterNum;
}

String _$chapterHighlightsHash() => r'898a44fb71ba02f4b0ac07edfda7a0975064f635';

abstract class _$ChapterHighlights
    extends BuildlessAutoDisposeAsyncNotifier<List<Highlight>> {
  late final int bookId;
  late final int chapterNum;

  FutureOr<List<Highlight>> build(int bookId, int chapterNum);
}

/// See also [ChapterHighlights].
@ProviderFor(ChapterHighlights)
const chapterHighlightsProvider = ChapterHighlightsFamily();

/// See also [ChapterHighlights].
class ChapterHighlightsFamily extends Family<AsyncValue<List<Highlight>>> {
  /// See also [ChapterHighlights].
  const ChapterHighlightsFamily();

  /// See also [ChapterHighlights].
  ChapterHighlightsProvider call(int bookId, int chapterNum) {
    return ChapterHighlightsProvider(bookId, chapterNum);
  }

  @override
  ChapterHighlightsProvider getProviderOverride(
    covariant ChapterHighlightsProvider provider,
  ) {
    return call(provider.bookId, provider.chapterNum);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'chapterHighlightsProvider';
}

/// See also [ChapterHighlights].
class ChapterHighlightsProvider
    extends
        AutoDisposeAsyncNotifierProviderImpl<
          ChapterHighlights,
          List<Highlight>
        > {
  /// See also [ChapterHighlights].
  ChapterHighlightsProvider(int bookId, int chapterNum)
    : this._internal(
        () => ChapterHighlights()
          ..bookId = bookId
          ..chapterNum = chapterNum,
        from: chapterHighlightsProvider,
        name: r'chapterHighlightsProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$chapterHighlightsHash,
        dependencies: ChapterHighlightsFamily._dependencies,
        allTransitiveDependencies:
            ChapterHighlightsFamily._allTransitiveDependencies,
        bookId: bookId,
        chapterNum: chapterNum,
      );

  ChapterHighlightsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.bookId,
    required this.chapterNum,
  }) : super.internal();

  final int bookId;
  final int chapterNum;

  @override
  FutureOr<List<Highlight>> runNotifierBuild(
    covariant ChapterHighlights notifier,
  ) {
    return notifier.build(bookId, chapterNum);
  }

  @override
  Override overrideWith(ChapterHighlights Function() create) {
    return ProviderOverride(
      origin: this,
      override: ChapterHighlightsProvider._internal(
        () => create()
          ..bookId = bookId
          ..chapterNum = chapterNum,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        bookId: bookId,
        chapterNum: chapterNum,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<ChapterHighlights, List<Highlight>>
  createElement() {
    return _ChapterHighlightsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ChapterHighlightsProvider &&
        other.bookId == bookId &&
        other.chapterNum == chapterNum;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, bookId.hashCode);
    hash = _SystemHash.combine(hash, chapterNum.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ChapterHighlightsRef
    on AutoDisposeAsyncNotifierProviderRef<List<Highlight>> {
  /// The parameter `bookId` of this provider.
  int get bookId;

  /// The parameter `chapterNum` of this provider.
  int get chapterNum;
}

class _ChapterHighlightsProviderElement
    extends
        AutoDisposeAsyncNotifierProviderElement<
          ChapterHighlights,
          List<Highlight>
        >
    with ChapterHighlightsRef {
  _ChapterHighlightsProviderElement(super.provider);

  @override
  int get bookId => (origin as ChapterHighlightsProvider).bookId;
  @override
  int get chapterNum => (origin as ChapterHighlightsProvider).chapterNum;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
