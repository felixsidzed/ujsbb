import sys, base64, compression.zstd as zstd
sys.stdout.write(base64.b64encode(zstd.compress(sys.argv[1].encode())).decode())
