import 'package:chat_gpt_sdk/chat_gpt_sdk.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../config/env_config.dart';
import '../constants/chat_prompts.dart';
import '../models/generated_playlist.dart';
import '../services/user_music_context_service.dart';
import '../utils/playlist_duration.dart';
import '../utils/playlist_response_parser.dart';
import '../widgets/playlist_track_card.dart';

/// Auto-generates a workout playlist from profile, health history, and settings.
class PlaylistGeneratorPage extends StatefulWidget {
  const PlaylistGeneratorPage({super.key});

  static const routeName = '/playlist-generator';

  /// Legacy route alias (home still may reference old path).
  static const legacyRouteName = '/chatbot';

  @override
  State<PlaylistGeneratorPage> createState() => _PlaylistGeneratorPageState();
}

class _PlaylistGeneratorPageState extends State<PlaylistGeneratorPage> {
  static const _bg = Color(0xFF0D2741);
  static const _gradient = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color(0x995EB5C5),
        Color(0xFF355C7C),
        Color(0xFF2B3F5E),
      ],
      stops: [0.0, 0.62, 1.0],
    ),
  );

  late final OpenAI? _openAI;
  final _scrollController = ScrollController();

  GeneratedPlaylist? _playlist;
  int? _sessionMinutes;
  bool _isLoading = false;
  String? _errorBanner;

  @override
  void initState() {
    super.initState();
    if (EnvConfig.hasOpenAiApiKey) {
      _openAI = OpenAI.instance.build(
        token: EnvConfig.openAiApiKey,
        orgId: EnvConfig.openAiOrgId,
        baseOption: HttpSetup(
          receiveTimeout: const Duration(seconds: 120),
          sendTimeout: const Duration(seconds: 120),
        ),
        enableLog: kDebugMode,
      );
      _generatePlaylist();
    } else {
      _openAI = null;
    }
  }

  Future<void> _generatePlaylist() async {
    if (_openAI == null) return;

    setState(() {
      _isLoading = true;
      _errorBanner = null;
      _playlist = null;
    });

    try {
      final profile = await UserMusicContextService().load();
      if (!mounted) return;

      final minutes = profile.targetPlaylistMinutes;
      final userPrompt = buildPlaylistUserPrompt(
        sessionMinutes: minutes,
        musicGenres: profile.musicGenres,
        musicTempo: profile.musicTempo,
        musicBpmMin: profile.musicBpmMin,
        musicBpmMax: profile.musicBpmMax,
        explicitLyricsOk: profile.explicitLyricsOk,
        musicPreference: profile.musicPreference,
        sessionReminders: profile.sessionReminders,
        heartRateAlerts: profile.heartRateAlerts,
        hapticFeedback: profile.hapticFeedback,
        restingHeartRate: profile.restingHeartRate,
        ageYears: profile.ageYears,
        sex: profile.sex,
      );

      final messages = <Map<String, String>>[
        {'role': 'system', 'content': glucoSyncPlaylistSystemPrompt},
        {'role': 'system', 'content': profile.toPromptSection()},
        {'role': 'user', 'content': userPrompt},
      ];

      GeneratedPlaylist? parsed;
      String lastRaw = '';
      final maxAttempts = PlaylistDuration.maxGenerationAttempts(minutes);
      final model = minutes >= 35 ? Gpt4oMiniChatModel() : GptTurboChatModel();
      final maxToken = PlaylistDuration.maxOutputTokens(minutes);

      for (var attempt = 0; attempt < maxAttempts; attempt++) {
        final response = await _openAI.onChatCompletion(
          request: ChatCompleteText(
            messages: messages,
            model: model,
            maxToken: maxToken,
          ),
        );
        lastRaw = response?.choices.first.message?.content.trim() ?? '';
        parsed = PlaylistResponseParser.tryParse(lastRaw);

        if (parsed == null) break;

        if (parsed.isWithinTolerance(minutes)) break;

        messages.add({'role': 'assistant', 'content': lastRaw});
        messages.add({
          'role': 'user',
          'content': buildPlaylistDurationCorrectionPrompt(
            targetMinutes: minutes,
            actualSeconds: parsed.computedDurationSeconds,
            previousJson: lastRaw,
          ),
        });
      }

      if (parsed != null &&
          PlaylistDuration.isTooShort(parsed.computedDurationSeconds, minutes)) {
        final maxExtensions = PlaylistDuration.maxExtensionAttempts(minutes);
        for (var ext = 0; ext < maxExtensions; ext++) {
          final current = parsed;
          if (current == null || current.isWithinTolerance(minutes)) break;

          final extensionResponse = await _openAI.onChatCompletion(
            request: ChatCompleteText(
              messages: [
                {'role': 'system', 'content': glucoSyncPlaylistSystemPrompt},
                {'role': 'system', 'content': profile.toPromptSection()},
                {
                  'role': 'user',
                  'content': buildPlaylistAddTracksPrompt(
                    targetMinutes: minutes,
                    currentSeconds: current.computedDurationSeconds,
                    existingSongTitles: current.songTitlesForDedup,
                  ),
                },
              ],
              model: model,
              maxToken: maxToken,
            ),
          );
          final extRaw =
              extensionResponse?.choices.first.message?.content.trim() ?? '';
          final moreTracks =
              PlaylistResponseParser.tryParseAdditionalTracks(extRaw);
          if (moreTracks == null || moreTracks.isEmpty) break;
          parsed = current.mergedWith(moreTracks);
        }
      }

      if (!mounted) return;

      setState(() {
        _sessionMinutes = minutes;
        _playlist = parsed;
        _isLoading = false;
        if (parsed == null) {
          _errorBanner = lastRaw.isEmpty
              ? 'No playlist was returned. Try again.'
              : 'Could not read the playlist format. Tap refresh to try again.';
        } else if (!parsed.isWithinTolerance(minutes)) {
          _errorBanner =
              'Playlist length is ~${parsed.formattedDurationLabel()} '
              '(target $minutes min). Tap refresh to regenerate.';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorBanner = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          const Positioned.fill(child: DecoratedBox(decoration: _gradient)),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        style: IconButton.styleFrom(
                          foregroundColor: Colors.white.withValues(alpha: 0.9),
                          backgroundColor: Colors.white.withValues(alpha: 0.10),
                        ),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded,
                            size: 18),
                      ),
                      Expanded(
                        child: Text(
                          'Playlist Generator',
                          textAlign: TextAlign.center,
                          style: textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Generate again',
                        onPressed:
                            _isLoading || _openAI == null ? null : _generatePlaylist,
                        style: IconButton.styleFrom(
                          foregroundColor: Colors.white.withValues(alpha: 0.9),
                          backgroundColor: Colors.white.withValues(alpha: 0.10),
                        ),
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                    ],
                  ),
                ),
                Divider(
                  height: 24,
                  thickness: 1,
                  color: Colors.white.withValues(alpha: 0.2),
                  indent: 16,
                  endIndent: 16,
                ),
                if (!EnvConfig.hasOpenAiApiKey)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Material(
                      color: const Color(0xFF5C4A1F),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          'Add OPENAI_API_KEY to `assets/.env` to generate playlists.',
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (_errorBanner != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Material(
                      color: const Color(0xFF5C2E2E),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          _errorBanner!,
                          style: textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.92),
                          ),
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: _isLoading
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const CircularProgressIndicator(
                                color: Color(0xFF5EB5C5),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Building your playlist…',
                                style: textTheme.titleMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        )
                      : _playlist == null
                          ? Center(
                              child: Text(
                                'No playlist yet.',
                                style: textTheme.bodyLarge?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.6),
                                ),
                              ),
                            )
                          : _PlaylistResultsView(
                              playlist: _playlist!,
                              sessionMinutes: _sessionMinutes,
                              scrollController: _scrollController,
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

class _PlaylistResultsView extends StatelessWidget {
  const _PlaylistResultsView({
    required this.playlist,
    required this.scrollController,
    this.sessionMinutes,
  });

  final GeneratedPlaylist playlist;
  final ScrollController scrollController;
  final int? sessionMinutes;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final totalLabel = playlist.totalMinutes ?? sessionMinutes;

    return CustomScrollView(
      controller: scrollController,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    Text(
                      "Here's a playlist",
                      style: textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      'generated specifically for you',
                      style: textTheme.titleSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.55),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                if (playlist.summary.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    playlist.summary,
                    style: textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.75),
                      height: 1.4,
                    ),
                  ),
                ],
                if (sessionMinutes != null) ...[
                  const SizedBox(height: 8),
                  Builder(
                    builder: (context) {
                      final actual = playlist.formattedDurationLabel();
                      final onTarget = playlist.isWithinTolerance(sessionMinutes!);
                      final target = sessionMinutes!;
                      return Text(
                        onTarget
                            ? '$actual total · target $target min'
                            : '$actual total · target $target min (off target)',
                        style: textTheme.labelLarge?.copyWith(
                          color: onTarget
                              ? const Color(0xFF5EB5C5)
                              : const Color(0xFFE8B86D),
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ] else if (totalLabel != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${playlist.formattedDurationLabel()} total',
                    style: textTheme.labelLarge?.copyWith(
                      color: const Color(0xFF5EB5C5),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 188,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) =>
                  PlaylistTrackCard(track: playlist.tracks[index]),
              childCount: playlist.tracks.length,
            ),
          ),
        ),
      ],
    );
  }
}
