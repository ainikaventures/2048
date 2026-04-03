class TileModel {
  static int _counter = 0;

  final int id;
  final int value;
  final int row;
  final int col;
  final bool isNew;
  final bool isMerged;

  TileModel({
    required this.value,
    required this.row,
    required this.col,
    this.isNew = false,
    this.isMerged = false,
  }) : id = ++_counter;

  // Used to create updated copies with same ID (for animation tracking)
  TileModel.withId({
    required this.id,
    required this.value,
    required this.row,
    required this.col,
    this.isNew = false,
    this.isMerged = false,
  });

  TileModel copyWith({
    int? value,
    int? row,
    int? col,
    bool? isNew,
    bool? isMerged,
  }) {
    return TileModel.withId(
      id: id,
      value: value ?? this.value,
      row: row ?? this.row,
      col: col ?? this.col,
      isNew: isNew ?? this.isNew,
      isMerged: isMerged ?? this.isMerged,
    );
  }
}
