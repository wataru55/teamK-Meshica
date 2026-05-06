///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import

part of 'strings.g.dart';

// Path: <root>
typedef TranslationsJa = Translations; // ignore: unused_element

class Translations with BaseTranslations<AppLocale, Translations> {
  /// Returns the current translations of the given [context].
  ///
  /// Usage:
  /// final t = Translations.of(context);
  static Translations of(BuildContext context) =>
      InheritedLocaleData.of<AppLocale, Translations>(context).translations;

  /// You can call this constructor and build your own translation instance of this locale.
  /// Constructing via the enum [AppLocale.build] is preferred.
  Translations({
    Map<String, Node>? overrides,
    PluralResolver? cardinalResolver,
    PluralResolver? ordinalResolver,
    TranslationMetadata<AppLocale, Translations>? meta,
  }) : assert(
         overrides == null,
         'Set "translation_overrides: true" in order to enable this feature.',
       ),
       $meta =
           meta ??
           TranslationMetadata(
             locale: AppLocale.ja,
             overrides: overrides ?? {},
             cardinalResolver: cardinalResolver,
             ordinalResolver: ordinalResolver,
           ) {
    $meta.setFlatMapFunction(_flatMapFunction);
  }

  /// Metadata for the translations of <ja>.
  @override
  final TranslationMetadata<AppLocale, Translations> $meta;

  /// Access flat map
  dynamic operator [](String key) => $meta.getTranslation(key);

  late final Translations _root = this; // ignore: unused_field

  Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) =>
      Translations(meta: meta ?? this.$meta);

  // Translations
  late final TranslationsCommonJa common = TranslationsCommonJa.internal(_root);
  late final TranslationsTabsJa tabs = TranslationsTabsJa.internal(_root);
  late final TranslationsLoginJa login = TranslationsLoginJa.internal(_root);
  late final TranslationsAuthGateJa authGate = TranslationsAuthGateJa.internal(_root);
  late final TranslationsHomeJa home = TranslationsHomeJa.internal(_root);
  late final TranslationsMatchmakingJa matchmaking = TranslationsMatchmakingJa.internal(_root);
  late final TranslationsChatJa chat = TranslationsChatJa.internal(_root);
  late final TranslationsProfileJa profile = TranslationsProfileJa.internal(_root);
  late final TranslationsDeveloperScreenJa developerScreen = TranslationsDeveloperScreenJa.internal(
    _root,
  );
  late final TranslationsHistoryJa history = TranslationsHistoryJa.internal(_root);
  late final TranslationsProfileEditJa profileEdit = TranslationsProfileEditJa.internal(_root);
  late final TranslationsPreviewJa preview = TranslationsPreviewJa.internal(_root);
}

// Path: common
class TranslationsCommonJa {
  TranslationsCommonJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'Meshica'
  String get brandName => 'Meshica';

  /// ja: '次へ'
  String get next => '次へ';

  /// ja: '閉じる'
  String get close => '閉じる';

  /// ja: '確認'
  String get confirm => '確認';

  /// ja: '再試行'
  String get retry => '再試行';

  /// ja: '保存'
  String get save => '保存';

  /// ja: '編集'
  String get edit => '編集';

  /// ja: 'キャンセル'
  String get cancel => 'キャンセル';

  /// ja: 'OK'
  String get ok => 'OK';

  /// ja: 'エラー'
  String get errorTitle => 'エラー';

  /// ja: 'プロフィールを更新しました'
  String get profileUpdated => 'プロフィールを更新しました';

  late final TranslationsCommonErrorMessagesJa errorMessages =
      TranslationsCommonErrorMessagesJa.internal(_root);
}

// Path: tabs
class TranslationsTabsJa {
  TranslationsTabsJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: '履歴'
  String get history => '履歴';

  /// ja: 'マッチング'
  String get home => 'マッチング';

  /// ja: 'プロフィール'
  String get profile => 'プロフィール';
}

// Path: login
class TranslationsLoginJa {
  TranslationsLoginJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'Meshicaへようこそ'
  String get heading => 'Meshicaへようこそ';

  /// ja: 'ログインにはPerman認証を用います'
  String get authDescription => 'ログインにはPerman認証を用います';

  /// ja: '@cyberagent.co.jp形式で入力'
  String get emailHint => '@cyberagent.co.jp形式で入力';

  /// ja: 'ログイン'
  String get cta => 'ログイン';

  /// ja: 'ログインに失敗しました。入力内容を確認して、もう一度お試しください。'
  String get failureMessage => 'ログインに失敗しました。入力内容を確認して、もう一度お試しください。';

  /// ja: '入力内容を確認してください'
  String get validationTitle => '入力内容を確認してください';

  late final TranslationsLoginValidationJa validation = TranslationsLoginValidationJa.internal(
    _root,
  );
  late final TranslationsLoginStatusJa status = TranslationsLoginStatusJa.internal(_root);
}

// Path: authGate
class TranslationsAuthGateJa {
  TranslationsAuthGateJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'ログイン状態を確認しています'
  String get checkingSession => 'ログイン状態を確認しています';

  /// ja: 'ログイン状態を更新しています'
  String get refreshing => 'ログイン状態を更新しています';

  /// ja: 'ホームへ移動しています'
  String get authenticated => 'ホームへ移動しています';

  /// ja: 'ログイン画面へ移動しています'
  String get unauthenticated => 'ログイン画面へ移動しています';

  /// ja: 'ログイン状態を確認できませんでした'
  String get failureTitle => 'ログイン状態を確認できませんでした';

  /// ja: 'ネットワーク接続を確認して、もう一度お試しください。'
  String get failureMessage => 'ネットワーク接続を確認して、もう一度お試しください。';

  /// ja: '再ログインする'
  String get loginAgain => '再ログインする';
}

// Path: home
class TranslationsHomeJa {
  TranslationsHomeJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: '素敵なランチの出会いを'
  String get heroTitle => '素敵なランチの出会いを';

  /// ja: '現在 {{count}} 名が待機中'
  String waitingCount({required Object count}) => '現在 ${count} 名が待機中';

  /// ja: '待機人数を確認中'
  String get loadingCount => '待機人数を確認中';

  /// ja: 'ホーム情報を読み込んでいます'
  String get loadingStatus => 'ホーム情報を読み込んでいます';

  /// ja: '最終更新 {{time}}'
  String lastUpdated({required Object time}) => '最終更新 ${time}';

  /// ja: '待機人数を再接続中'
  String get reconnecting => '待機人数を再接続中';

  /// ja: '待機画面へ移動しています'
  String get redirecting => '待機画面へ移動しています';

  late final TranslationsHomeBuddyJa buddy = TranslationsHomeBuddyJa.internal(_root);
  late final TranslationsHomeMatchStartJa matchStart = TranslationsHomeMatchStartJa.internal(_root);
}

// Path: matchmaking
class TranslationsMatchmakingJa {
  TranslationsMatchmakingJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'グループチャットへ'
  String get openChat => 'グループチャットへ';

  late final TranslationsMatchmakingErrorJa error = TranslationsMatchmakingErrorJa.internal(_root);
  late final TranslationsMatchmakingSearchingJa searching =
      TranslationsMatchmakingSearchingJa.internal(_root);
  late final TranslationsMatchmakingMatchedJa matched = TranslationsMatchmakingMatchedJa.internal(
    _root,
  );
}

// Path: chat
class TranslationsChatJa {
  TranslationsChatJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'メッセージを入力'
  String get messageHint => 'メッセージを入力';

  /// ja: 'mechicaちゃん'
  String get botName => 'mechicaちゃん';

  /// ja: 'チャットを再接続中'
  String get reconnecting => 'チャットを再接続中';

  /// ja: '過去のメッセージを読み込めませんでした'
  String get loadMoreFailed => '過去のメッセージを読み込めませんでした';

  late final TranslationsChatMissingPartyJa missingParty = TranslationsChatMissingPartyJa.internal(
    _root,
  );
  late final TranslationsChatMissingCurrentUserJa missingCurrentUser =
      TranslationsChatMissingCurrentUserJa.internal(_root);
  late final TranslationsChatRecommendationsJa recommendations =
      TranslationsChatRecommendationsJa.internal(_root);
}

// Path: profile
class TranslationsProfileJa {
  TranslationsProfileJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final TranslationsProfileMissingCurrentUserJa missingCurrentUser =
      TranslationsProfileMissingCurrentUserJa.internal(_root);

  /// ja: '自己紹介はまだ設定されていません。'
  String get bioPlaceholder => '自己紹介はまだ設定されていません。';

  /// ja: 'もっと見る'
  String get bioExpand => 'もっと見る';

  /// ja: '閉じる'
  String get bioCollapse => '閉じる';

  /// ja: '勤務情報'
  String get workInfo => '勤務情報';

  /// ja: '所属'
  String get organization => '所属';

  late final TranslationsProfileLogoutJa logout = TranslationsProfileLogoutJa.internal(_root);
}

// Path: developerScreen
class TranslationsDeveloperScreenJa {
  TranslationsDeveloperScreenJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'Developer'
  String get title => 'Developer';

  /// ja: '非 production 環境でアプリ状態を確認するための画面です。'
  String get description => '非 production 環境でアプリ状態を確認するための画面です。';

  late final TranslationsDeveloperScreenUnavailableJa unavailable =
      TranslationsDeveloperScreenUnavailableJa.internal(_root);
  late final TranslationsDeveloperScreenFailureJa failure =
      TranslationsDeveloperScreenFailureJa.internal(_root);
  late final TranslationsDeveloperScreenSectionsJa sections =
      TranslationsDeveloperScreenSectionsJa.internal(_root);
  late final TranslationsDeveloperScreenFieldsJa fields =
      TranslationsDeveloperScreenFieldsJa.internal(_root);
  late final TranslationsDeveloperScreenValuesJa values =
      TranslationsDeveloperScreenValuesJa.internal(_root);
  late final TranslationsDeveloperScreenActionsJa actions =
      TranslationsDeveloperScreenActionsJa.internal(_root);
  late final TranslationsDeveloperScreenDummyToggleJa dummyToggle =
      TranslationsDeveloperScreenDummyToggleJa.internal(_root);
  late final TranslationsDeveloperScreenImagePickerJa imagePicker =
      TranslationsDeveloperScreenImagePickerJa.internal(_root);
  late final TranslationsDeveloperScreenEmptyJa empty = TranslationsDeveloperScreenEmptyJa.internal(
    _root,
  );
  late final TranslationsDeveloperScreenPreferenceTypesJa preferenceTypes =
      TranslationsDeveloperScreenPreferenceTypesJa.internal(_root);
  late final TranslationsDeveloperScreenSecureStorageJa secureStorage =
      TranslationsDeveloperScreenSecureStorageJa.internal(_root);
  late final TranslationsDeveloperScreenSnackBarJa snackBar =
      TranslationsDeveloperScreenSnackBarJa.internal(_root);
}

// Path: history
class TranslationsHistoryJa {
  TranslationsHistoryJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'マッチ履歴'
  String get title => 'マッチ履歴';

  /// ja: '参加したグループチャットを確認できます'
  String get description => '参加したグループチャットを確認できます';

  /// ja: 'まだ履歴はありません'
  String get empty => 'まだ履歴はありません';

  /// ja: 'チャットを開始しましょう！'
  String get noMessage => 'チャットを開始しましょう！';

  /// ja: '今日'
  String get today => '今日';

  /// ja: '昨日'
  String get yesterday => '昨日';

  late final TranslationsHistoryFiltersJa filters = TranslationsHistoryFiltersJa.internal(_root);
}

// Path: profileEdit
class TranslationsProfileEditJa {
  TranslationsProfileEditJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: '編集'
  String get title => '編集';

  /// ja: '名前を入力してください。'
  String get nameRequired => '名前を入力してください。';

  /// ja: '{{current}} / {{max}}'
  String characterCounter({required Object current, required Object max}) => '${current} / ${max}';

  /// ja: 'プロフィール画像を変更できます。'
  String get avatarHint => 'プロフィール画像を変更できます。';

  /// ja: 'プロフィール画像を変更'
  String get avatarAction => 'プロフィール画像を変更';

  /// ja: 'もう一度選ぶ'
  String get avatarRetry => 'もう一度選ぶ';

  /// ja: 'プロフィール画像を選択'
  String get avatarSourceTitle => 'プロフィール画像を選択';

  /// ja: '画像ライブラリから選択'
  String get avatarSourceGallery => '画像ライブラリから選択';

  /// ja: 'カメラで撮影'
  String get avatarSourceCamera => 'カメラで撮影';

  /// ja: 'プロフィール画像を更新しました'
  String get avatarUploadSuccess => 'プロフィール画像を更新しました';

  /// ja: 'プロフィール画像を更新できませんでした。画像を確認して、もう一度お試しください。'
  String get avatarUploadFailure => 'プロフィール画像を更新できませんでした。画像を確認して、もう一度お試しください。';

  late final TranslationsProfileEditAvatarStatusJa avatarStatus =
      TranslationsProfileEditAvatarStatusJa.internal(_root);

  /// ja: '自己紹介はまだ設定されていません。'
  String get bioPlaceholder => '自己紹介はまだ設定されていません。';

  late final TranslationsProfileEditSectionsJa sections =
      TranslationsProfileEditSectionsJa.internal(_root);
  late final TranslationsProfileEditFieldsJa fields = TranslationsProfileEditFieldsJa.internal(
    _root,
  );
}

// Path: preview
class TranslationsPreviewJa {
  TranslationsPreviewJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations
  late final TranslationsPreviewAlertDialogJa alertDialog =
      TranslationsPreviewAlertDialogJa.internal(_root);
  late final TranslationsPreviewConfirmAlertDialogJa confirmAlertDialog =
      TranslationsPreviewConfirmAlertDialogJa.internal(_root);
  late final TranslationsPreviewAppSuccessSnackBarJa appSuccessSnackBar =
      TranslationsPreviewAppSuccessSnackBarJa.internal(_root);
  late final TranslationsPreviewAppTextFieldJa appTextField =
      TranslationsPreviewAppTextFieldJa.internal(_root);
  late final TranslationsPreviewLoadingOverlayJa loadingOverlay =
      TranslationsPreviewLoadingOverlayJa.internal(_root);
  late final TranslationsPreviewPrimaryButtonJa primaryButton =
      TranslationsPreviewPrimaryButtonJa.internal(_root);
  late final TranslationsPreviewProfileImageIconJa profileImageIcon =
      TranslationsPreviewProfileImageIconJa.internal(_root);
}

// Path: common.errorMessages
class TranslationsCommonErrorMessagesJa {
  TranslationsCommonErrorMessagesJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'ネットワーク接続を確認して、もう一度お試しください。'
  String get network => 'ネットワーク接続を確認して、もう一度お試しください。';

  /// ja: '再度ログインしてから、もう一度お試しください。'
  String get auth => '再度ログインしてから、もう一度お試しください。';

  /// ja: 'この機能を利用する権限がありません。'
  String get permission => 'この機能を利用する権限がありません。';

  /// ja: '表示しようとした情報は現在利用できません。'
  String get notFound => '表示しようとした情報は現在利用できません。';

  /// ja: '入力内容に不足または誤りがあります。'
  String get validation => '入力内容に不足または誤りがあります。';

  /// ja: '条件を確認して、もう一度お試しください。'
  String get domain => '条件を確認して、もう一度お試しください。';

  /// ja: '必要であれば、もう一度操作してください。'
  String get requestCanceled => '必要であれば、もう一度操作してください。';

  /// ja: '画像の処理に失敗しました。画像ファイルを確認して、もう一度お試しください。'
  String get imageUpload => '画像の処理に失敗しました。画像ファイルを確認して、もう一度お試しください。';

  /// ja: 'しばらくしてから、もう一度お試しください。'
  String get unknown => 'しばらくしてから、もう一度お試しください。';
}

// Path: login.validation
class TranslationsLoginValidationJa {
  TranslationsLoginValidationJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'メールアドレスを入力してください。'
  String get emptyEmail => 'メールアドレスを入力してください。';

  /// ja: '@cyberagent.co.jp形式で入力してください。'
  String get invalidFormat => '@cyberagent.co.jp形式で入力してください。';
}

// Path: login.status
class TranslationsLoginStatusJa {
  TranslationsLoginStatusJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'ログインを開始しています'
  String get starting => 'ログインを開始しています';

  /// ja: '認証画面を開いています'
  String get redirecting => '認証画面を開いています';

  /// ja: 'ログイン情報を確認しています'
  String get completing => 'ログイン情報を確認しています';

  /// ja: 'ログインが完了しました'
  String get success => 'ログインが完了しました';
}

// Path: home.buddy
class TranslationsHomeBuddyJa {
  TranslationsHomeBuddyJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'バディ機能'
  String get title => 'バディ機能';

  /// ja: '友人と一緒にマッチングに参加'
  String get description => '友人と一緒にマッチングに参加';

  /// ja: 'バディを組む'
  String get cta => 'バディを組む';

  /// ja: 'バディ連携に失敗しました。もう一度お試しください。'
  String get failed => 'バディ連携に失敗しました。もう一度お試しください。';

  /// ja: 'バディ済み'
  String get linkedLabel => 'バディ済み';

  /// ja: '解除'
  String get unlink => '解除';

  /// ja: 'バディ情報を読み込んでいます'
  String get profileLoading => 'バディ情報を読み込んでいます';

  /// ja: 'バディ情報を読み込めません'
  String get profileUnavailable => 'バディ情報を読み込めません';

  /// ja: 'バディ情報を読み込めません。'
  String get profileLoadFailed => 'バディ情報を読み込めません。';

  /// ja: '再読み込み'
  String get profileRetry => '再読み込み';

  /// ja: 'バディ情報を確認できません。時間をおいて再度お試しください。'
  String get contractError => 'バディ情報を確認できません。時間をおいて再度お試しください。';

  /// ja: '位置情報を許可してから、もう一度お試しください。'
  String get locationPermissionRequired => '位置情報を許可してから、もう一度お試しください。';

  /// ja: 'バディ解除に失敗しました。もう一度お試しください。'
  String get unlinkFailed => 'バディ解除に失敗しました。もう一度お試しください。';

  late final TranslationsHomeBuddyInviteCodeJa inviteCode =
      TranslationsHomeBuddyInviteCodeJa.internal(_root);
  late final TranslationsHomeBuddyInviteCodeInputJa inviteCodeInput =
      TranslationsHomeBuddyInviteCodeInputJa.internal(_root);
  late final TranslationsHomeBuddyUnlinkConfirmJa unlinkConfirm =
      TranslationsHomeBuddyUnlinkConfirmJa.internal(_root);
}

// Path: home.matchStart
class TranslationsHomeMatchStartJa {
  TranslationsHomeMatchStartJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'マッチング開始'
  String get label => 'マッチング開始';

  List<String> get speeches => [
    'おはよー',
    'おなかすいたね',
    'ランチ仲間さがそ',
    '今日はなに食べる？',
    'いいお店あるかな',
  ];
}

// Path: matchmaking.error
class TranslationsMatchmakingErrorJa {
  TranslationsMatchmakingErrorJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: '接続がタイムアウトしました'
  String get timeoutTitle => '接続がタイムアウトしました';

  /// ja: '待機中の接続が時間切れになりました。ホームに戻って、もう一度お試しください。'
  String get timeoutDescription => '待機中の接続が時間切れになりました。ホームに戻って、もう一度お試しください。';

  /// ja: '位置情報が必要です'
  String get locationRequiredTitle => '位置情報が必要です';

  /// ja: '近くのメンバーとマッチングするため、位置情報を許可してからもう一度お試しください。'
  String get locationRequiredDescription => '近くのメンバーとマッチングするため、位置情報を許可してからもう一度お試しください。';

  /// ja: '現在地を取得できませんでした'
  String get locationFailureTitle => '現在地を取得できませんでした';

  /// ja: '位置情報を許可してから、もう一度お試しください。'
  String get locationPermissionDescription => '位置情報を許可してから、もう一度お試しください。';

  /// ja: '端末の位置情報サービスを有効にしてから、もう一度お試しください。'
  String get locationServiceDisabledDescription => '端末の位置情報サービスを有効にしてから、もう一度お試しください。';

  /// ja: '現在地の取得に時間がかかっています。少し時間をおいて再度お試しください。'
  String get locationTimeoutDescription => '現在地の取得に時間がかかっています。少し時間をおいて再度お試しください。';

  /// ja: '現在地を利用できません。時間をおいて再度お試しください。'
  String get locationUnavailableDescription => '現在地を利用できません。時間をおいて再度お試しください。';

  /// ja: 'ホームへ戻る'
  String get goHome => 'ホームへ戻る';
}

// Path: matchmaking.searching
class TranslationsMatchmakingSearchingJa {
  TranslationsMatchmakingSearchingJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'Searching'
  String get headline => 'Searching';

  /// ja: 'Searching...'
  String get semantics => 'Searching...';

  /// ja: 'ぴったりなメンバーを探しています 少々お待ちください！'
  String get message => 'ぴったりなメンバーを探しています\n少々お待ちください！';
}

// Path: matchmaking.matched
class TranslationsMatchmakingMatchedJa {
  TranslationsMatchmakingMatchedJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'Matched!!'
  String get headline => 'Matched!!';

  /// ja: 'Matched!!'
  String get semantics => 'Matched!!';

  /// ja: '素晴らしいメンバーが見つかりました！ まずは挨拶から始めましょう！'
  String get message => '素晴らしいメンバーが見つかりました！\nまずは挨拶から始めましょう！';
}

// Path: chat.missingParty
class TranslationsChatMissingPartyJa {
  TranslationsChatMissingPartyJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'チャットを表示できません'
  String get title => 'チャットを表示できません';

  /// ja: 'チャットルームの情報を確認できません。履歴やマッチ結果から再度開いてください。'
  String get description => 'チャットルームの情報を確認できません。履歴やマッチ結果から再度開いてください。';
}

// Path: chat.missingCurrentUser
class TranslationsChatMissingCurrentUserJa {
  TranslationsChatMissingCurrentUserJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'チャットを表示できません'
  String get title => 'チャットを表示できません';

  /// ja: 'ログイン情報を確認できないため、チャットをまだ表示できません。ログイン後に再度お試しください。'
  String get description => 'ログイン情報を確認できないため、チャットをまだ表示できません。ログイン後に再度お試しください。';
}

// Path: chat.recommendations
class TranslationsChatRecommendationsJa {
  TranslationsChatRecommendationsJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'お店のレコメンド'
  String get restaurant => 'お店のレコメンド';

  /// ja: '話題のレコメンド'
  String get topic => '話題のレコメンド';
}

// Path: profile.missingCurrentUser
class TranslationsProfileMissingCurrentUserJa {
  TranslationsProfileMissingCurrentUserJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'プロフィールを表示できません'
  String get title => 'プロフィールを表示できません';

  /// ja: 'ログイン情報を確認できないため、自分のプロフィールをまだ表示できません。ログイン後に再度お試しください。'
  String get description => 'ログイン情報を確認できないため、自分のプロフィールをまだ表示できません。ログイン後に再度お試しください。';
}

// Path: profile.logout
class TranslationsProfileLogoutJa {
  TranslationsProfileLogoutJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'ログアウト'
  String get button => 'ログアウト';

  /// ja: 'ログアウトしますか？'
  String get confirmTitle => 'ログアウトしますか？';

  /// ja: 'この端末のログイン情報を削除します。再度利用するにはログインが必要です。'
  String get confirmMessage => 'この端末のログイン情報を削除します。再度利用するにはログインが必要です。';

  /// ja: 'ログアウト'
  String get confirmAction => 'ログアウト';

  /// ja: 'ログアウトできませんでした'
  String get failureTitle => 'ログアウトできませんでした';
}

// Path: developerScreen.unavailable
class TranslationsDeveloperScreenUnavailableJa {
  TranslationsDeveloperScreenUnavailableJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: '開発者画面は利用できません'
  String get title => '開発者画面は利用できません';

  /// ja: 'production 環境では開発者向け情報の表示と設定変更を無効にしています。'
  String get description => 'production 環境では開発者向け情報の表示と設定変更を無効にしています。';
}

// Path: developerScreen.failure
class TranslationsDeveloperScreenFailureJa {
  TranslationsDeveloperScreenFailureJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: '開発者情報を読み込めませんでした'
  String get title => '開発者情報を読み込めませんでした';

  /// ja: '端末内の状態を確認できませんでした。時間をおいて再試行してください。'
  String get description => '端末内の状態を確認できませんでした。時間をおいて再試行してください。';
}

// Path: developerScreen.sections
class TranslationsDeveloperScreenSectionsJa {
  TranslationsDeveloperScreenSectionsJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'Dart Defines'
  String get dartDefines => 'Dart Defines';

  /// ja: '起動時に dart-define から読み込まれた設定値です。'
  String get dartDefinesDescription => '起動時に dart-define から読み込まれた設定値です。';

  /// ja: 'Provider Values'
  String get providerValues => 'Provider Values';

  /// ja: '現在の Provider から解決できるユーザー情報です。'
  String get providerValuesDescription => '現在の Provider から解決できるユーザー情報です。';

  /// ja: 'Image Picker Test'
  String get imagePickerTest => 'Image Picker Test';

  /// ja: '一時的な画像アップロード検証用に、OS の画像ライブラリ picker / カメラと編集 UI を起動します。'
  String get imagePickerTestDescription =>
      '一時的な画像アップロード検証用に、OS の画像ライブラリ picker / カメラと編集 UI を起動します。';

  /// ja: 'Local Storage'
  String get localStorage => 'Local Storage';

  /// ja: 'PreferencesStorage の値と SecureStorage の安全な状態だけを表示します。'
  String get localStorageDescription => 'PreferencesStorage の値と SecureStorage の安全な状態だけを表示します。';

  /// ja: 'PreferencesStorage'
  String get preferences => 'PreferencesStorage';

  /// ja: 'SecureStorage'
  String get secureStorage => 'SecureStorage';
}

// Path: developerScreen.fields
class TranslationsDeveloperScreenFieldsJa {
  TranslationsDeveloperScreenFieldsJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'current user ID'
  String get currentUserId => 'current user ID';

  /// ja: 'current avatar URL'
  String get currentUserAvatarUrl => 'current avatar URL';

  /// ja: 'session user ID'
  String get sessionUserId => 'session user ID';

  /// ja: 'key'
  String get preferenceKey => 'key';

  /// ja: 'value'
  String get preferenceValue => 'value';

  /// ja: 'filename'
  String get pickedImageFilename => 'filename';

  /// ja: 'content type'
  String get pickedImageContentType => 'content type';

  /// ja: 'size'
  String get pickedImageSizeBytes => 'size';

  /// ja: 'path'
  String get pickedImagePath => 'path';
}

// Path: developerScreen.values
class TranslationsDeveloperScreenValuesJa {
  TranslationsDeveloperScreenValuesJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: '未設定'
  String get unset => '未設定';

  /// ja: '未解決'
  String get unresolved => '未解決';
}

// Path: developerScreen.actions
class TranslationsDeveloperScreenActionsJa {
  TranslationsDeveloperScreenActionsJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'コピー'
  String get copy => 'コピー';

  /// ja: 'キーをコピー'
  String get copyKey => 'キーをコピー';

  /// ja: '値をコピー'
  String get copyValue => '値をコピー';
}

// Path: developerScreen.dummyToggle
class TranslationsDeveloperScreenDummyToggleJa {
  TranslationsDeveloperScreenDummyToggleJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'developer.dummy_toggle.enabled'
  String get title => 'developer.dummy_toggle.enabled';

  /// ja: '保存導線の検証用です。他 feature の挙動は変更しません。'
  String get description => '保存導線の検証用です。他 feature の挙動は変更しません。';
}

// Path: developerScreen.imagePicker
class TranslationsDeveloperScreenImagePickerJa {
  TranslationsDeveloperScreenImagePickerJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: '画像ライブラリから選択'
  String get pickFromGallery => '画像ライブラリから選択';

  /// ja: 'カメラで撮影'
  String get takePhoto => 'カメラで撮影';

  /// ja: '選択画像を編集'
  String get editSelected => '選択画像を編集';

  /// ja: '画像を選択中...'
  String get picking => '画像を選択中...';

  /// ja: '画像を編集中...'
  String get editing => '画像を編集中...';

  /// ja: 'まだ画像は選択されていません。'
  String get empty => 'まだ画像は選択されていません。';

  /// ja: 'まだ編集済み画像はありません。'
  String get editEmpty => 'まだ編集済み画像はありません。';

  /// ja: '選択画像'
  String get pickedResultTitle => '選択画像';

  /// ja: '編集済み画像'
  String get editedResultTitle => '編集済み画像';
}

// Path: developerScreen.empty
class TranslationsDeveloperScreenEmptyJa {
  TranslationsDeveloperScreenEmptyJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: '保存済みの non-sensitive な値はありません。'
  String get preferences => '保存済みの non-sensitive な値はありません。';

  /// ja: '保存済みの secure state はありません。'
  String get secureStorage => '保存済みの secure state はありません。';
}

// Path: developerScreen.preferenceTypes
class TranslationsDeveloperScreenPreferenceTypesJa {
  TranslationsDeveloperScreenPreferenceTypesJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'bool'
  String get boolValue => 'bool';

  /// ja: 'int'
  String get intValue => 'int';

  /// ja: 'double'
  String get doubleValue => 'double';

  /// ja: 'String'
  String get stringValue => 'String';

  /// ja: 'StringList'
  String get stringListValue => 'StringList';

  /// ja: 'unsupported'
  String get unsupported => 'unsupported';
}

// Path: developerScreen.secureStorage
class TranslationsDeveloperScreenSecureStorageJa {
  TranslationsDeveloperScreenSecureStorageJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: '{{present}} / {{total}} keys'
  String detail({required Object present, required Object total}) => '${present} / ${total} keys';

  late final TranslationsDeveloperScreenSecureStorageGroupsJa groups =
      TranslationsDeveloperScreenSecureStorageGroupsJa.internal(_root);
  late final TranslationsDeveloperScreenSecureStorageStatusJa status =
      TranslationsDeveloperScreenSecureStorageStatusJa.internal(_root);
}

// Path: developerScreen.snackBar
class TranslationsDeveloperScreenSnackBarJa {
  TranslationsDeveloperScreenSnackBarJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'コピーしました'
  String get copied => 'コピーしました';

  /// ja: '保存しました'
  String get saved => '保存しました';

  /// ja: '画像を選択しました'
  String get imagePicked => '画像を選択しました';

  /// ja: '画像を編集しました'
  String get imageEdited => '画像を編集しました';
}

// Path: history.filters
class TranslationsHistoryFiltersJa {
  TranslationsHistoryFiltersJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: '最近のチャット'
  String get recentChats => '最近のチャット';

  /// ja: '最近のグループ'
  String get recentGroups => '最近のグループ';
}

// Path: profileEdit.avatarStatus
class TranslationsProfileEditAvatarStatusJa {
  TranslationsProfileEditAvatarStatusJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: '画像を選択しています...'
  String get picking => '画像を選択しています...';

  /// ja: '画像を編集しています...'
  String get cropping => '画像を編集しています...';

  /// ja: '画像を整えています...'
  String get processing => '画像を整えています...';

  /// ja: 'アップロードの準備をしています...'
  String get preparing => 'アップロードの準備をしています...';

  /// ja: 'プロフィール画像をアップロードしています...'
  String get uploading => 'プロフィール画像をアップロードしています...';

  /// ja: 'プロフィールへ反映しています...'
  String get finalizing => 'プロフィールへ反映しています...';
}

// Path: profileEdit.sections
class TranslationsProfileEditSectionsJa {
  TranslationsProfileEditSectionsJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'プロフィール'
  String get profile => 'プロフィール';

  /// ja: '勤務情報'
  String get workInfo => '勤務情報';
}

// Path: profileEdit.fields
class TranslationsProfileEditFieldsJa {
  TranslationsProfileEditFieldsJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'NAME'
  String get name => 'NAME';

  /// ja: 'BIO'
  String get bio => 'BIO';

  /// ja: '所属'
  String get organization => '所属';
}

// Path: preview.alertDialog
class TranslationsPreviewAlertDialogJa {
  TranslationsPreviewAlertDialogJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'タイトル'
  String get title => 'タイトル';

  /// ja: 'サブタイトル'
  String get subtitle => 'サブタイトル';
}

// Path: preview.confirmAlertDialog
class TranslationsPreviewConfirmAlertDialogJa {
  TranslationsPreviewConfirmAlertDialogJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'キャンセル'
  String get cancel => 'キャンセル';

  /// ja: 'OK'
  String get confirm => 'OK';
}

// Path: preview.appSuccessSnackBar
class TranslationsPreviewAppSuccessSnackBarJa {
  TranslationsPreviewAppSuccessSnackBarJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: '成功時の軽いフィードバックを画面下部で返す想定です。'
  String get description => '成功時の軽いフィードバックを画面下部で返す想定です。';
}

// Path: preview.appTextField
class TranslationsPreviewAppTextFieldJa {
  TranslationsPreviewAppTextFieldJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'メールアドレス'
  String get emailLabel => 'メールアドレス';

  /// ja: 'メールアドレスを入力'
  String get emailHint => 'メールアドレスを入力';

  /// ja: '社用メールアドレスを入力してください'
  String get emailHelper => '社用メールアドレスを入力してください';
}

// Path: preview.loadingOverlay
class TranslationsPreviewLoadingOverlayJa {
  TranslationsPreviewLoadingOverlayJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: '今日のランチ候補を探しています'
  String get headline => '今日のランチ候補を探しています';

  /// ja: '通信中は操作を止めて、結果が揃うまでそのまま待てる状態を想定しています。'
  String get description => '通信中は操作を止めて、結果が揃うまでそのまま待てる状態を想定しています。';
}

// Path: preview.primaryButton
class TranslationsPreviewPrimaryButtonJa {
  TranslationsPreviewPrimaryButtonJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: '続ける'
  String get continueLabel => '続ける';
}

// Path: preview.profileImageIcon
class TranslationsPreviewProfileImageIconJa {
  TranslationsPreviewProfileImageIconJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'Figma で選択した画像アイコンを共通コンポーネント化した状態です。'
  String get largeDescription => 'Figma で選択した画像アイコンを共通コンポーネント化した状態です。';

  /// ja: '一覧やカード内でも使いやすいように小さいサイズでも確認できます。'
  String get smallDescription => '一覧やカード内でも使いやすいように小さいサイズでも確認できます。';
}

// Path: home.buddy.inviteCode
class TranslationsHomeBuddyInviteCodeJa {
  TranslationsHomeBuddyInviteCodeJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: '招待コードを表示'
  String get showButton => '招待コードを表示';

  /// ja: 'バディ招待コード'
  String get title => 'バディ招待コード';

  /// ja: '近くにいる相手にこのコードを見せてください。QR か 6 文字コードでバディを組めます。'
  String get description => '近くにいる相手にこのコードを見せてください。QR か 6 文字コードでバディを組めます。';

  /// ja: '現在地を確認して招待コードを発行しています'
  String get loading => '現在地を確認して招待コードを発行しています';

  /// ja: '再取得'
  String get refresh => '再取得';

  /// ja: '有効期限 {{time}}'
  String expiresAt({required Object time}) => '有効期限 ${time}';

  /// ja: '有効期限が切れています。再取得してください。'
  String get expired => '有効期限が切れています。再取得してください。';
}

// Path: home.buddy.inviteCodeInput
class TranslationsHomeBuddyInviteCodeInputJa {
  TranslationsHomeBuddyInviteCodeInputJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'コード入力・QR 読み取り'
  String get openButton => 'コード入力・QR 読み取り';

  /// ja: '相手のコードを入力'
  String get title => '相手のコードを入力';

  /// ja: '相手の招待コードを入力するか、アプリ内カメラで QR を読み取ってください。'
  String get description => '相手の招待コードを入力するか、アプリ内カメラで QR を読み取ってください。';

  /// ja: 'INVITE CODE'
  String get label => 'INVITE CODE';

  /// ja: '6文字のコード'
  String get hint => '6文字のコード';

  /// ja: 'QR を読み取る'
  String get openScanner => 'QR を読み取る';

  /// ja: 'QR 読み取りを閉じる'
  String get hideScanner => 'QR 読み取りを閉じる';

  /// ja: '送信'
  String get submit => '送信';

  late final TranslationsHomeBuddyInviteCodeInputErrorsJa errors =
      TranslationsHomeBuddyInviteCodeInputErrorsJa.internal(_root);
}

// Path: home.buddy.unlinkConfirm
class TranslationsHomeBuddyUnlinkConfirmJa {
  TranslationsHomeBuddyUnlinkConfirmJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'バディを解除しますか？'
  String get title => 'バディを解除しますか？';

  /// ja: '解除すると、次回からは一人でマッチングに参加します。'
  String get description => '解除すると、次回からは一人でマッチングに参加します。';
}

// Path: developerScreen.secureStorage.groups
class TranslationsDeveloperScreenSecureStorageGroupsJa {
  TranslationsDeveloperScreenSecureStorageGroupsJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'session credential'
  String get sessionCredential => 'session credential';

  /// ja: 'pending auth flow'
  String get pendingAuthFlow => 'pending auth flow';

  /// ja: 'install guard'
  String get installGuard => 'install guard';
}

// Path: developerScreen.secureStorage.status
class TranslationsDeveloperScreenSecureStorageStatusJa {
  TranslationsDeveloperScreenSecureStorageStatusJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: 'exists'
  String get exists => 'exists';

  /// ja: 'empty'
  String get empty => 'empty';

  /// ja: 'unknown'
  String get unknown => 'unknown';
}

// Path: home.buddy.inviteCodeInput.errors
class TranslationsHomeBuddyInviteCodeInputErrorsJa {
  TranslationsHomeBuddyInviteCodeInputErrorsJa.internal(this._root);

  final Translations _root; // ignore: unused_field

  // Translations

  /// ja: '6 文字の招待コードを入力してください。'
  String get empty => '6 文字の招待コードを入力してください。';

  /// ja: '招待コードを確認して、もう一度お試しください。'
  String get invalid => '招待コードを確認して、もう一度お試しください。';

  /// ja: 'このコードは利用できません。相手と近くにいる状態で再度お試しください。'
  String get unavailable => 'このコードは利用できません。相手と近くにいる状態で再度お試しください。';

  /// ja: '位置情報を許可してから、もう一度お試しください。'
  String get locationPermission => '位置情報を許可してから、もう一度お試しください。';

  /// ja: '端末の位置情報サービスを有効にしてから、もう一度お試しください。'
  String get locationService => '端末の位置情報サービスを有効にしてから、もう一度お試しください。';

  /// ja: '現在地を取得できませんでした。少し時間をおいて再度お試しください。'
  String get locationTimeout => '現在地を取得できませんでした。少し時間をおいて再度お試しください。';

  /// ja: '現在地を利用できません。時間をおいて再度お試しください。'
  String get locationUnavailable => '現在地を利用できません。時間をおいて再度お試しください。';
}

/// The flat map containing all translations for locale <ja>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
  dynamic _flatMapFunction(String path) {
    return switch (path) {
      'common.brandName' => 'Meshica',
      'common.next' => '次へ',
      'common.close' => '閉じる',
      'common.confirm' => '確認',
      'common.retry' => '再試行',
      'common.save' => '保存',
      'common.edit' => '編集',
      'common.cancel' => 'キャンセル',
      'common.ok' => 'OK',
      'common.errorTitle' => 'エラー',
      'common.profileUpdated' => 'プロフィールを更新しました',
      'common.errorMessages.network' => 'ネットワーク接続を確認して、もう一度お試しください。',
      'common.errorMessages.auth' => '再度ログインしてから、もう一度お試しください。',
      'common.errorMessages.permission' => 'この機能を利用する権限がありません。',
      'common.errorMessages.notFound' => '表示しようとした情報は現在利用できません。',
      'common.errorMessages.validation' => '入力内容に不足または誤りがあります。',
      'common.errorMessages.domain' => '条件を確認して、もう一度お試しください。',
      'common.errorMessages.requestCanceled' => '必要であれば、もう一度操作してください。',
      'common.errorMessages.imageUpload' => '画像の処理に失敗しました。画像ファイルを確認して、もう一度お試しください。',
      'common.errorMessages.unknown' => 'しばらくしてから、もう一度お試しください。',
      'tabs.history' => '履歴',
      'tabs.home' => 'マッチング',
      'tabs.profile' => 'プロフィール',
      'login.heading' => 'Meshicaへようこそ',
      'login.authDescription' => 'ログインにはPerman認証を用います',
      'login.emailHint' => '@cyberagent.co.jp形式で入力',
      'login.cta' => 'ログイン',
      'login.failureMessage' => 'ログインに失敗しました。入力内容を確認して、もう一度お試しください。',
      'login.validationTitle' => '入力内容を確認してください',
      'login.validation.emptyEmail' => 'メールアドレスを入力してください。',
      'login.validation.invalidFormat' => '@cyberagent.co.jp形式で入力してください。',
      'login.status.starting' => 'ログインを開始しています',
      'login.status.redirecting' => '認証画面を開いています',
      'login.status.completing' => 'ログイン情報を確認しています',
      'login.status.success' => 'ログインが完了しました',
      'authGate.checkingSession' => 'ログイン状態を確認しています',
      'authGate.refreshing' => 'ログイン状態を更新しています',
      'authGate.authenticated' => 'ホームへ移動しています',
      'authGate.unauthenticated' => 'ログイン画面へ移動しています',
      'authGate.failureTitle' => 'ログイン状態を確認できませんでした',
      'authGate.failureMessage' => 'ネットワーク接続を確認して、もう一度お試しください。',
      'authGate.loginAgain' => '再ログインする',
      'home.heroTitle' => '素敵なランチの出会いを',
      'home.waitingCount' => ({required Object count}) => '現在 ${count} 名が待機中',
      'home.loadingCount' => '待機人数を確認中',
      'home.loadingStatus' => 'ホーム情報を読み込んでいます',
      'home.lastUpdated' => ({required Object time}) => '最終更新 ${time}',
      'home.reconnecting' => '待機人数を再接続中',
      'home.redirecting' => '待機画面へ移動しています',
      'home.buddy.title' => 'バディ機能',
      'home.buddy.description' => '友人と一緒にマッチングに参加',
      'home.buddy.cta' => 'バディを組む',
      'home.buddy.failed' => 'バディ連携に失敗しました。もう一度お試しください。',
      'home.buddy.linkedLabel' => 'バディ済み',
      'home.buddy.unlink' => '解除',
      'home.buddy.profileLoading' => 'バディ情報を読み込んでいます',
      'home.buddy.profileUnavailable' => 'バディ情報を読み込めません',
      'home.buddy.profileLoadFailed' => 'バディ情報を読み込めません。',
      'home.buddy.profileRetry' => '再読み込み',
      'home.buddy.contractError' => 'バディ情報を確認できません。時間をおいて再度お試しください。',
      'home.buddy.locationPermissionRequired' => '位置情報を許可してから、もう一度お試しください。',
      'home.buddy.unlinkFailed' => 'バディ解除に失敗しました。もう一度お試しください。',
      'home.buddy.inviteCode.showButton' => '招待コードを表示',
      'home.buddy.inviteCode.title' => 'バディ招待コード',
      'home.buddy.inviteCode.description' => '近くにいる相手にこのコードを見せてください。QR か 6 文字コードでバディを組めます。',
      'home.buddy.inviteCode.loading' => '現在地を確認して招待コードを発行しています',
      'home.buddy.inviteCode.refresh' => '再取得',
      'home.buddy.inviteCode.expiresAt' => ({required Object time}) => '有効期限 ${time}',
      'home.buddy.inviteCode.expired' => '有効期限が切れています。再取得してください。',
      'home.buddy.inviteCodeInput.openButton' => 'コード入力・QR 読み取り',
      'home.buddy.inviteCodeInput.title' => '相手のコードを入力',
      'home.buddy.inviteCodeInput.description' => '相手の招待コードを入力するか、アプリ内カメラで QR を読み取ってください。',
      'home.buddy.inviteCodeInput.label' => 'INVITE CODE',
      'home.buddy.inviteCodeInput.hint' => '6文字のコード',
      'home.buddy.inviteCodeInput.openScanner' => 'QR を読み取る',
      'home.buddy.inviteCodeInput.hideScanner' => 'QR 読み取りを閉じる',
      'home.buddy.inviteCodeInput.submit' => '送信',
      'home.buddy.inviteCodeInput.errors.empty' => '6 文字の招待コードを入力してください。',
      'home.buddy.inviteCodeInput.errors.invalid' => '招待コードを確認して、もう一度お試しください。',
      'home.buddy.inviteCodeInput.errors.unavailable' => 'このコードは利用できません。相手と近くにいる状態で再度お試しください。',
      'home.buddy.inviteCodeInput.errors.locationPermission' => '位置情報を許可してから、もう一度お試しください。',
      'home.buddy.inviteCodeInput.errors.locationService' => '端末の位置情報サービスを有効にしてから、もう一度お試しください。',
      'home.buddy.inviteCodeInput.errors.locationTimeout' => '現在地を取得できませんでした。少し時間をおいて再度お試しください。',
      'home.buddy.inviteCodeInput.errors.locationUnavailable' => '現在地を利用できません。時間をおいて再度お試しください。',
      'home.buddy.unlinkConfirm.title' => 'バディを解除しますか？',
      'home.buddy.unlinkConfirm.description' => '解除すると、次回からは一人でマッチングに参加します。',
      'home.matchStart.label' => 'マッチング開始',
      'home.matchStart.speeches.0' => 'おはよー',
      'home.matchStart.speeches.1' => 'おなかすいたね',
      'home.matchStart.speeches.2' => 'ランチ仲間さがそ',
      'home.matchStart.speeches.3' => '今日はなに食べる？',
      'home.matchStart.speeches.4' => 'いいお店あるかな',
      'matchmaking.openChat' => 'グループチャットへ',
      'matchmaking.error.timeoutTitle' => '接続がタイムアウトしました',
      'matchmaking.error.timeoutDescription' => '待機中の接続が時間切れになりました。ホームに戻って、もう一度お試しください。',
      'matchmaking.error.locationRequiredTitle' => '位置情報が必要です',
      'matchmaking.error.locationRequiredDescription' =>
        '近くのメンバーとマッチングするため、位置情報を許可してからもう一度お試しください。',
      'matchmaking.error.locationFailureTitle' => '現在地を取得できませんでした',
      'matchmaking.error.locationPermissionDescription' => '位置情報を許可してから、もう一度お試しください。',
      'matchmaking.error.locationServiceDisabledDescription' => '端末の位置情報サービスを有効にしてから、もう一度お試しください。',
      'matchmaking.error.locationTimeoutDescription' => '現在地の取得に時間がかかっています。少し時間をおいて再度お試しください。',
      'matchmaking.error.locationUnavailableDescription' => '現在地を利用できません。時間をおいて再度お試しください。',
      'matchmaking.error.goHome' => 'ホームへ戻る',
      'matchmaking.searching.headline' => 'Searching',
      'matchmaking.searching.semantics' => 'Searching...',
      'matchmaking.searching.message' => 'ぴったりなメンバーを探しています\n少々お待ちください！',
      'matchmaking.matched.headline' => 'Matched!!',
      'matchmaking.matched.semantics' => 'Matched!!',
      'matchmaking.matched.message' => '素晴らしいメンバーが見つかりました！\nまずは挨拶から始めましょう！',
      'chat.messageHint' => 'メッセージを入力',
      'chat.botName' => 'mechicaちゃん',
      'chat.reconnecting' => 'チャットを再接続中',
      'chat.loadMoreFailed' => '過去のメッセージを読み込めませんでした',
      'chat.missingParty.title' => 'チャットを表示できません',
      'chat.missingParty.description' => 'チャットルームの情報を確認できません。履歴やマッチ結果から再度開いてください。',
      'chat.missingCurrentUser.title' => 'チャットを表示できません',
      'chat.missingCurrentUser.description' => 'ログイン情報を確認できないため、チャットをまだ表示できません。ログイン後に再度お試しください。',
      'chat.recommendations.restaurant' => 'お店のレコメンド',
      'chat.recommendations.topic' => '話題のレコメンド',
      'profile.missingCurrentUser.title' => 'プロフィールを表示できません',
      'profile.missingCurrentUser.description' =>
        'ログイン情報を確認できないため、自分のプロフィールをまだ表示できません。ログイン後に再度お試しください。',
      'profile.bioPlaceholder' => '自己紹介はまだ設定されていません。',
      'profile.bioExpand' => 'もっと見る',
      'profile.bioCollapse' => '閉じる',
      'profile.workInfo' => '勤務情報',
      'profile.organization' => '所属',
      'profile.logout.button' => 'ログアウト',
      'profile.logout.confirmTitle' => 'ログアウトしますか？',
      'profile.logout.confirmMessage' => 'この端末のログイン情報を削除します。再度利用するにはログインが必要です。',
      'profile.logout.confirmAction' => 'ログアウト',
      'profile.logout.failureTitle' => 'ログアウトできませんでした',
      'developerScreen.title' => 'Developer',
      'developerScreen.description' => '非 production 環境でアプリ状態を確認するための画面です。',
      'developerScreen.unavailable.title' => '開発者画面は利用できません',
      'developerScreen.unavailable.description' => 'production 環境では開発者向け情報の表示と設定変更を無効にしています。',
      'developerScreen.failure.title' => '開発者情報を読み込めませんでした',
      'developerScreen.failure.description' => '端末内の状態を確認できませんでした。時間をおいて再試行してください。',
      'developerScreen.sections.dartDefines' => 'Dart Defines',
      'developerScreen.sections.dartDefinesDescription' => '起動時に dart-define から読み込まれた設定値です。',
      'developerScreen.sections.providerValues' => 'Provider Values',
      'developerScreen.sections.providerValuesDescription' => '現在の Provider から解決できるユーザー情報です。',
      'developerScreen.sections.imagePickerTest' => 'Image Picker Test',
      'developerScreen.sections.imagePickerTestDescription' =>
        '一時的な画像アップロード検証用に、OS の画像ライブラリ picker / カメラと編集 UI を起動します。',
      'developerScreen.sections.localStorage' => 'Local Storage',
      'developerScreen.sections.localStorageDescription' =>
        'PreferencesStorage の値と SecureStorage の安全な状態だけを表示します。',
      'developerScreen.sections.preferences' => 'PreferencesStorage',
      'developerScreen.sections.secureStorage' => 'SecureStorage',
      'developerScreen.fields.currentUserId' => 'current user ID',
      'developerScreen.fields.currentUserAvatarUrl' => 'current avatar URL',
      'developerScreen.fields.sessionUserId' => 'session user ID',
      'developerScreen.fields.preferenceKey' => 'key',
      'developerScreen.fields.preferenceValue' => 'value',
      'developerScreen.fields.pickedImageFilename' => 'filename',
      'developerScreen.fields.pickedImageContentType' => 'content type',
      'developerScreen.fields.pickedImageSizeBytes' => 'size',
      'developerScreen.fields.pickedImagePath' => 'path',
      'developerScreen.values.unset' => '未設定',
      'developerScreen.values.unresolved' => '未解決',
      'developerScreen.actions.copy' => 'コピー',
      'developerScreen.actions.copyKey' => 'キーをコピー',
      'developerScreen.actions.copyValue' => '値をコピー',
      'developerScreen.dummyToggle.title' => 'developer.dummy_toggle.enabled',
      'developerScreen.dummyToggle.description' => '保存導線の検証用です。他 feature の挙動は変更しません。',
      'developerScreen.imagePicker.pickFromGallery' => '画像ライブラリから選択',
      'developerScreen.imagePicker.takePhoto' => 'カメラで撮影',
      'developerScreen.imagePicker.editSelected' => '選択画像を編集',
      'developerScreen.imagePicker.picking' => '画像を選択中...',
      'developerScreen.imagePicker.editing' => '画像を編集中...',
      'developerScreen.imagePicker.empty' => 'まだ画像は選択されていません。',
      'developerScreen.imagePicker.editEmpty' => 'まだ編集済み画像はありません。',
      'developerScreen.imagePicker.pickedResultTitle' => '選択画像',
      'developerScreen.imagePicker.editedResultTitle' => '編集済み画像',
      'developerScreen.empty.preferences' => '保存済みの non-sensitive な値はありません。',
      'developerScreen.empty.secureStorage' => '保存済みの secure state はありません。',
      'developerScreen.preferenceTypes.boolValue' => 'bool',
      'developerScreen.preferenceTypes.intValue' => 'int',
      'developerScreen.preferenceTypes.doubleValue' => 'double',
      'developerScreen.preferenceTypes.stringValue' => 'String',
      'developerScreen.preferenceTypes.stringListValue' => 'StringList',
      'developerScreen.preferenceTypes.unsupported' => 'unsupported',
      'developerScreen.secureStorage.detail' =>
        ({required Object present, required Object total}) => '${present} / ${total} keys',
      'developerScreen.secureStorage.groups.sessionCredential' => 'session credential',
      'developerScreen.secureStorage.groups.pendingAuthFlow' => 'pending auth flow',
      'developerScreen.secureStorage.groups.installGuard' => 'install guard',
      'developerScreen.secureStorage.status.exists' => 'exists',
      'developerScreen.secureStorage.status.empty' => 'empty',
      'developerScreen.secureStorage.status.unknown' => 'unknown',
      'developerScreen.snackBar.copied' => 'コピーしました',
      'developerScreen.snackBar.saved' => '保存しました',
      'developerScreen.snackBar.imagePicked' => '画像を選択しました',
      'developerScreen.snackBar.imageEdited' => '画像を編集しました',
      'history.title' => 'マッチ履歴',
      'history.description' => '参加したグループチャットを確認できます',
      'history.empty' => 'まだ履歴はありません',
      'history.noMessage' => 'チャットを開始しましょう！',
      'history.today' => '今日',
      'history.yesterday' => '昨日',
      'history.filters.recentChats' => '最近のチャット',
      'history.filters.recentGroups' => '最近のグループ',
      'profileEdit.title' => '編集',
      'profileEdit.nameRequired' => '名前を入力してください。',
      'profileEdit.characterCounter' =>
        ({required Object current, required Object max}) => '${current} / ${max}',
      'profileEdit.avatarHint' => 'プロフィール画像を変更できます。',
      'profileEdit.avatarAction' => 'プロフィール画像を変更',
      'profileEdit.avatarRetry' => 'もう一度選ぶ',
      'profileEdit.avatarSourceTitle' => 'プロフィール画像を選択',
      'profileEdit.avatarSourceGallery' => '画像ライブラリから選択',
      'profileEdit.avatarSourceCamera' => 'カメラで撮影',
      'profileEdit.avatarUploadSuccess' => 'プロフィール画像を更新しました',
      'profileEdit.avatarUploadFailure' => 'プロフィール画像を更新できませんでした。画像を確認して、もう一度お試しください。',
      'profileEdit.avatarStatus.picking' => '画像を選択しています...',
      'profileEdit.avatarStatus.cropping' => '画像を編集しています...',
      'profileEdit.avatarStatus.processing' => '画像を整えています...',
      'profileEdit.avatarStatus.preparing' => 'アップロードの準備をしています...',
      'profileEdit.avatarStatus.uploading' => 'プロフィール画像をアップロードしています...',
      'profileEdit.avatarStatus.finalizing' => 'プロフィールへ反映しています...',
      'profileEdit.bioPlaceholder' => '自己紹介はまだ設定されていません。',
      'profileEdit.sections.profile' => 'プロフィール',
      'profileEdit.sections.workInfo' => '勤務情報',
      'profileEdit.fields.name' => 'NAME',
      'profileEdit.fields.bio' => 'BIO',
      'profileEdit.fields.organization' => '所属',
      'preview.alertDialog.title' => 'タイトル',
      'preview.alertDialog.subtitle' => 'サブタイトル',
      'preview.confirmAlertDialog.cancel' => 'キャンセル',
      'preview.confirmAlertDialog.confirm' => 'OK',
      'preview.appSuccessSnackBar.description' => '成功時の軽いフィードバックを画面下部で返す想定です。',
      'preview.appTextField.emailLabel' => 'メールアドレス',
      'preview.appTextField.emailHint' => 'メールアドレスを入力',
      'preview.appTextField.emailHelper' => '社用メールアドレスを入力してください',
      'preview.loadingOverlay.headline' => '今日のランチ候補を探しています',
      'preview.loadingOverlay.description' => '通信中は操作を止めて、結果が揃うまでそのまま待てる状態を想定しています。',
      'preview.primaryButton.continueLabel' => '続ける',
      'preview.profileImageIcon.largeDescription' => 'Figma で選択した画像アイコンを共通コンポーネント化した状態です。',
      'preview.profileImageIcon.smallDescription' => '一覧やカード内でも使いやすいように小さいサイズでも確認できます。',
      _ => null,
    };
  }
}
