import 'package:feedback_os_flutter/feedback_os_flutter.dart';
import 'package:feedback_os_flutter/src/features/realtime/data/models/realtime_frame_parser.dart';
import 'package:feedback_os_flutter/src/features/threads/data/models/my_feedback_item_model.dart';
import 'package:feedback_os_flutter/src/features/threads/data/models/thread_detail_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const json = {
    'state': 'ready',
    'version': '2.4.1',
    'platform': 'ios',
    'store_url': 'https://apps.apple.com/app/id1',
  };
  const fix = FixInfo(
    state: FixState.ready,
    version: '2.4.1',
    platform: 'ios',
    storeUrl: 'https://apps.apple.com/app/id1',
  );

  test('FixInfo reads the API object and ignores what it does not know', () {
    expect(FixInfo.tryParse(json), fix);
    expect(FixInfo.tryParse(fix.toJson()), fix);
    expect(FixInfo.tryParse(null), isNull);
    expect(FixInfo.tryParse('ready'), isNull);
    expect(FixInfo.tryParse({'state': 'later'}), isNull);
  });

  test('items and threads carry relation and fix; older servers send neither',
      () {
    final item = MyFeedbackItemModel.fromJson(
      const {'id': 'a', 'relation': 'voted', 'fix': json},
    );
    expect(item.relation, FeedbackRelation.voted);
    expect(item.fix, fix);
    expect(MyFeedbackItemModel.fromJson(item.toJson()).fix, fix);

    final thread = ThreadDetailModel.fromJson(
      const {'id': 'a', 'relation': 'voted', 'fix': json},
    );
    expect(thread.relation, FeedbackRelation.voted);
    expect(ThreadDetailModel.fromEntity(thread).fix, fix);

    final old = ThreadDetailModel.fromJson(const {'id': 'a'});
    expect(old.relation, FeedbackRelation.submitted);
    expect(old.fix, isNull);
  });

  test('live events', () {
    final shipped = parseRealtimeFrame(
      '{"type":"item.status_changed","item_id":"i","from_status":"open",'
      '"to_status":"shipped","fix":{"state":"available","version":"2.4.1"}}',
    ) as StatusChanged;
    expect(shipped.fix?.state, FixState.available);

    final arrived = parseRealtimeFrame(
      '{"type":"item.fix_available","item_id":"i","version":"2.4.1"}',
    ) as FixAvailable;
    expect(arrived.itemId, 'i');
    expect(arrived.version, '2.4.1');
    expect(parseRealtimeFrame('{"type":"item.fix_available"}'), isNull);
  });
}
