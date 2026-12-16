# starter_package

{{DESCRIPTION}}

## Install

```sh
dart pub add starter_package
```

## Use

```dart
import 'package:starter_package/starter_package.dart';

void main() {
  const backoff = Backoff(base: Duration(milliseconds: 200), max: Duration(seconds: 10));
  for (final delay in backoff.schedule(5)) {
    print(delay); // about 0.1–0.2 s, 0.2–0.4 s, 0.4–0.8 s, ...
  }
}
```

## Learn more

The source, the decision records and the example app are in the [repository](https://github.com/{{OWNER}}/{{REPO}}).
