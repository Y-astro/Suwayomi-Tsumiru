// Copyright (c) 2026 Contributors to the Suwayomi project
//
// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../library/domain/category/category_model.dart';
import '../../../../library/presentation/category/controller/edit_category_controller.dart';
import '../../../../library/presentation/library/controller/library_manga_list.dart';
import '../../../domain/manga/manga_model.dart';

final droppedUpdatesMangaIdsProvider = FutureProvider.autoDispose<List<int>>((
  ref,
) async {
  final library = await ref.watch(libraryMangaListProvider.future);
  if (!ref.mounted || library == null) return const [];
  return droppedUpdatesMangaIds(ref, library);
});

FutureOr<List<int>> droppedUpdatesMangaIds(Ref ref, List<MangaDto> library) {
  if (!library.any((manga) => manga.categories.nodes.isNotEmpty)) return const [];
  return ref.watch(categoryControllerProvider.future).then(
    (value) => _droppedIds(library, value ?? const []),
  );
}

List<int> _droppedIds(List<MangaDto> library, List<CategoryDto> categories) {
  final droppedIds = {
    for (final category in categories)
      if (category.name.trim().toLowerCase() == 'dropped') category.id,
  };
  if (droppedIds.isEmpty) return const [];
  final mangaIds = {
    for (final manga in library)
      if (manga.categories.nodes.any((node) => droppedIds.contains(node.id)))
        manga.id,
  };
  return mangaIds.toList()..sort();
}
