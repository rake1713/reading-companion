enum ReadingStatus {
  want('Want to read'),
  reading('Reading'),
  done('Done');

  const ReadingStatus(this.label);

  final String label;
}
