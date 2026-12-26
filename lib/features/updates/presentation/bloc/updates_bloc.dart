import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:traveller_manager/features/updates/domain/entities/update_message_entity.dart';
import 'package:traveller_manager/features/updates/domain/usecases/updates_usecases.dart';

abstract class UpdatesEvent extends Equatable {
  const UpdatesEvent();
  @override
  List<Object?> get props => [];
}

class UpdatesLoadRequested extends UpdatesEvent {
  const UpdatesLoadRequested();
}

class UpdatesFilterChanged extends UpdatesEvent {
  final String filter; // All trips | JY 214
  const UpdatesFilterChanged(this.filter);
  @override
  List<Object?> get props => [filter];
}

class UpdateMarkedRead extends UpdatesEvent {
  final String messageId;
  const UpdateMarkedRead(this.messageId);
  @override
  List<Object?> get props => [messageId];
}

class UpdatesState extends Equatable {
  final bool isLoading;
  final List<UpdateMessageEntity> messages;
  final String filter;
  final String? errorMessage;

  const UpdatesState({
    this.isLoading = false,
    this.messages = const [],
    this.filter = 'All trips',
    this.errorMessage,
  });

  int get unreadCount => messages.where((m) => !m.isRead).length;

  List<UpdateMessageEntity> get filteredMessages {
    if (filter == 'All trips') return messages;
    return messages.where((m) => m.flightNumber == filter).toList();
  }

  UpdatesState copyWith({
    bool? isLoading,
    List<UpdateMessageEntity>? messages,
    String? filter,
    String? errorMessage,
  }) {
    return UpdatesState(
      isLoading: isLoading ?? this.isLoading,
      messages: messages ?? this.messages,
      filter: filter ?? this.filter,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [isLoading, messages, filter, errorMessage];
}

class UpdatesBloc extends Bloc<UpdatesEvent, UpdatesState> {
  final GetUpdatesUseCase getUpdates;
  final MarkUpdateReadUseCase markUpdateRead;

  UpdatesBloc({
    required this.getUpdates,
    required this.markUpdateRead,
  }) : super(const UpdatesState()) {
    on<UpdatesLoadRequested>(_onLoad);
    on<UpdatesFilterChanged>(_onFilterChanged);
    on<UpdateMarkedRead>(_onMarkRead);
  }

  Future<void> _onLoad(UpdatesLoadRequested event, Emitter<UpdatesState> emit) async {
    emit(state.copyWith(isLoading: true));
    final res = await getUpdates();
    res.fold(
      (f) => emit(state.copyWith(isLoading: false, errorMessage: f.message)),
      (msgs) => emit(state.copyWith(isLoading: false, messages: msgs)),
    );
  }

  void _onFilterChanged(UpdatesFilterChanged event, Emitter<UpdatesState> emit) {
    emit(state.copyWith(filter: event.filter));
  }

  Future<void> _onMarkRead(UpdateMarkedRead event, Emitter<UpdatesState> emit) async {
    await markUpdateRead(event.messageId);
    final updated = state.messages
        .map((m) => m.id == event.messageId ? m.copyWith(isRead: true) : m)
        .toList();
    emit(state.copyWith(messages: updated));
  }
}
