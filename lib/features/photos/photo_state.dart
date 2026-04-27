import '../../data/models/work_photo_record.dart';

class PhotoState {
  const PhotoState({
    required this.items,
    required this.isBusy,
    required this.search,
    required this.selectedProject,
    required this.selectedClient,
    this.error,
  });

  final List<WorkPhotoRecord> items;
  final bool isBusy;
  final String search;
  final String? selectedProject;
  final String? selectedClient;
  final String? error;

  List<String> get projectSuggestions {
    final values = <String>{};
    for (final item in items) {
      final project = item.projectName?.trim();
      if (project != null && project.isNotEmpty) {
        values.add(project);
      }
    }
    return values.toList()..sort();
  }

  List<String> get clientSuggestions {
    final values = <String>{};
    for (final item in items) {
      final client = item.clientName?.trim();
      if (client != null && client.isNotEmpty) {
        values.add(client);
      }
    }
    return values.toList()..sort();
  }

  List<WorkPhotoRecord> get filtered {
    final key = search.trim().toLowerCase();
    if (key.isEmpty) return items;
    return items.where((item) {
      final haystack = [
        item.note,
        item.projectName,
        item.clientName,
        item.placeName,
        ...item.tags,
      ].whereType<String>().join(' ').toLowerCase();
      return haystack.contains(key);
    }).toList();
  }

  PhotoState copyWith({
    List<WorkPhotoRecord>? items,
    bool? isBusy,
    String? search,
    String? selectedProject,
    String? selectedClient,
    String? error,
  }) {
    return PhotoState(
      items: items ?? this.items,
      isBusy: isBusy ?? this.isBusy,
      search: search ?? this.search,
      selectedProject: selectedProject ?? this.selectedProject,
      selectedClient: selectedClient ?? this.selectedClient,
      error: error,
    );
  }

  factory PhotoState.initial() {
    return const PhotoState(
      items: [],
      isBusy: false,
      search: '',
      selectedProject: null,
      selectedClient: null,
    );
  }
}
