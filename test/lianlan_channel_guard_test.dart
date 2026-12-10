import 'package:flutter_test/flutter_test.dart';

import 'package:feiniu_music/app/services/lxscript/lx_script_runtime.dart';

void main() {
  test('只认聆澜取址 URL 上的平台代号', () {
    expect(
      lianlanMusicSource(
        Uri.parse(
          'https://source.shiqianjiang.cn/api/music/url?source=kg&songId=1&quality=flac',
        ),
      ),
      'kg',
    );
    expect(
      lianlanMusicSource(Uri.parse('https://c.y.qq.com/soso/fcgi-bin/search')),
      isNull,
    );
  });

  test('无通道和限流秒数', () {
    expect(
      lianlanNoChannel('Error: no channel available'),
      isTrue,
    );
    expect(lianlanNoChannel('网易云音乐未返回播放链接'), isFalse);
    expect(
      lianlanRateLimitSeconds('请求过于频繁：每60秒最多50次，稍后重试（约41秒）'),
      41,
    );
    expect(lianlanRateLimitSeconds('too many'), 60);
  });

  test('域名解析失败和超时要熔断，普通业务错误不要', () {
    expect(
      lxHostFailureKind(
        "SocketException: Failed host lookup: 'yy.zddyr.top' "
        '(OS Error: nodename nor servname provided, or not known, errno = 8)',
      ),
      'dns',
    );
    expect(
      lxHostFailureKind(
        'DioException [receive timeout]: The request took longer than 0:00:04.500000',
      ),
      'timeout',
    );
    expect(lxHostFailureKind('HTTP 403 Forbidden'), isNull);
    expect(lxHostFailureKind('no channel available'), isNull);
  });
}
