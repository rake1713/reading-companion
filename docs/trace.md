# A planted crash and its stack trace

What I planted: in `lib/features/shelf/shelf_entry.dart` I changed line 53 to

```dart
pagesRead: (json['pagesRead'] as double).toInt(),
```

MockAPI and the fake send `pagesRead` as `120`, and `jsonDecode` makes that an `int`, not a `double`.
Then I called `ShelfEntry.fromJson(entry.toJson())` in a test. The output:

```
00:00 +0 -1: crash [E]
  type 'int' is not a subtype of type 'double' in type cast
  package:reading_tracker/features/shelf/shelf_entry.dart 53:35  new ShelfEntry.fromJson
  test/zz_trace_test.dart 8:16                                   main.<fn>
```

How I read it:

- **Message:** `type 'int' is not a subtype of type 'double' in type cast`, so an `as double` got an int.
- **First own frame:** `shelf_entry.dart 53:35`. Line 53 is `pagesRead`, and column 35 is the `as`. The frame is the top line because the error happened in my code, not inside Flutter.
- **Path:** the test called `ShelfEntry.fromJson`, and `fromJson` crashed on the cast. In the app the same error comes through `HttpShelfRepository._parse`, which turns it into `BadResponseException('shelf: ...')`, and the shelf shows "Something went wrong".

The fix is what the code has now: `read<num>(json, 'pagesRead').toInt()`. A `num` takes both `120` and `120.0`.
The test `a number with a dot is still read as int` in `test/features/shelf/shelf_entry_test.dart` keeps it fixed.
