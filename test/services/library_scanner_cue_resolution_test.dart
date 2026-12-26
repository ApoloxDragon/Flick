import 'package:flutter_test/flutter_test.dart';

import 'package:flick/services/cue_file_service.dart';
import 'package:flick/services/library_scanner_service.dart';

void main() {
  const albumDir = '/storage/1234-5678/Music/Album';
  const files = {
    albumDir: {
      '01 - one.flac': '$albumDir/01 - One.flac',
      '02 - two.flac': '$albumDir/02 - Two.flac',
    },
  };

  group('LibraryScannerService.resolveCueAudioPath', () {
    test('resolves an exact basename', () {
      expect(
        LibraryScannerService.resolveCueAudioPath(
          cuePath: '$albumDir/album.cue',
          audioFile: '01 - One.flac',
          audioFilesByDir: files,
        ),
        '$albumDir/01 - One.flac',
      );
    });

    test('resolves a stale extension through a unique stem', () {
      expect(
        LibraryScannerService.resolveCueAudioPath(
          cuePath: '$albumDir/album.cue',
          audioFile: '01 - One.wav',
          audioFilesByDir: files,
        ),
        '$albumDir/01 - One.flac',
      );
    });

    test('resolves a relative subdirectory', () {
      const nested = {
        '$albumDir/disc1': {'01.flac': '$albumDir/disc1/01.flac'},
      };
      expect(
        LibraryScannerService.resolveCueAudioPath(
          cuePath: '$albumDir/album.cue',
          audioFile: 'disc1/01.flac',
          audioFilesByDir: nested,
        ),
        '$albumDir/disc1/01.flac',
      );
    });

    test('refuses to guess between multiple same-stem files', () {
      const ambiguous = {
        albumDir: {
          '01 - one.flac': '$albumDir/01 - One.flac',
          '01 - one.wav': '$albumDir/01 - One.wav',
        },
      };
      expect(
        LibraryScannerService.resolveCueAudioPath(
          cuePath: '$albumDir/album.cue',
          audioFile: '01 - One.ape',
          audioFilesByDir: ambiguous,
        ),
        isNull,
      );
    });

    test('returns null when the referenced file is absent', () {
      expect(
        LibraryScannerService.resolveCueAudioPath(
          cuePath: '$albumDir/album.cue',
          audioFile: 'missing.flac',
          audioFilesByDir: files,
        ),
        isNull,
      );
    });
  });

  // Real layouts: the band name was added to the files after ripping, and the
  // sheets still use the old name.
  group('LibraryScannerService.bindCueSheets', () {
    const dir = '/storage/emulated/0/Music/Fleshgod Apocalypse/2011 - Agony';
    const song = '$dir/Fleshgod Apocalypse - Agony.flac';
    const agony = {
      dir: {'fleshgod apocalypse - agony.flac': song},
    };

    Map<String, String> bind(
      Map<String, String> sheets,
      Map<String, Map<String, String>> files,
    ) {
      final result = <String, CueSheet>{};
      for (final MapEntry(key: path, value: content) in sheets.entries) {
        LibraryScannerService.bindCueSheets(
          CueFileService().parseCueSheets(content, cueFilePath: path),
          cuePath: path,
          audioFilesByDir: files,
          result: result,
        );
      }
      return result.map((path, sheet) => MapEntry(path, sheet.title ?? ''));
    }

    String sheet(String title, List<String> files) => [
      'TITLE "$title"',
      for (final (i, file) in files.indexed) ...[
        'FILE "$file" WAVE',
        '  TRACK 0${i + 1} AUDIO',
        '    INDEX 01 00:00:00',
      ],
    ].join('\r\n');

    test('binds a renamed rip through the name of its sheet', () {
      for (final name in ['.flac.cue', '.wav.cue', '.cue']) {
        expect(
          bind({
            '$dir/Fleshgod Apocalypse - Agony$name': sheet('Agony', [
              'Agony.flac',
            ]),
          }, agony),
          {song: 'Agony'},
          reason: name,
        );
      }
    });

    test('binds a renamed rip that is the only audio file next to it', () {
      expect(
        bind({
          '$dir/disc.cue': sheet('Agony', ['Range.wav']),
        }, agony),
        {song: 'Agony'},
      );
    });

    test('keeps dots in a title', () {
      const files = {
        dir: {
          'vol. 1.flac': '$dir/Vol. 1.flac',
          'vol. 2.flac': '$dir/Vol. 2.flac',
        },
      };
      expect(
        bind({
          '$dir/Vol. 2.cue': sheet('Two', ['CDImage.wav']),
        }, files),
        {'$dir/Vol. 2.flac': 'Two'},
      );
    });

    test('does not guess between several audio files', () {
      const files = {
        dir: {'a.flac': '$dir/a.flac', 'b.flac': '$dir/b.flac'},
      };
      expect(
        bind({
          '$dir/album.cue': sheet('Album', ['Range.wav']),
        }, files),
        isEmpty,
      );
    });

    test('does not bind a sheet with several files to a single one', () {
      expect(
        bind({
          '$dir/album.cue': sheet('Album', ['01.wav', '02.wav']),
        }, agony),
        isEmpty,
      );
    });

    test('prefers the sheet that names the file, in any order', () {
      final exact = MapEntry(
        '$dir/a.cue',
        sheet('Exact', ['Fleshgod Apocalypse - Agony.flac']),
      );
      final renamed = MapEntry('$dir/b.cue', sheet('Old name', ['Agony.wav']));
      for (final order in [
        [exact, renamed],
        [renamed, exact],
      ]) {
        expect(bind(Map.fromEntries(order), agony), {song: 'Exact'});
      }
    });
  });
}
