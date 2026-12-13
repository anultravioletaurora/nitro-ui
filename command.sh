set -e
E=${EVIDENCE_DIR:-/tmp/evidence}; mkdir -p "$E"
H=nitro_harness
SRC=packages/nitro-networking/third-party/nitro-fetch/WebSocketConnection.cpp
SW=packages/nitro-networking/Sources/NitroUINetworking/WebSocketURL.swift
awk '/^struct ParsedUrl \{/{p=1} /^static bool hasScheme/{p=0} p' $SRC > $H/parse.inc
awk '/^void WebSocketConnection::validateUrl/{p=1} p{print} p&&/^}/{exit}' $SRC | sed 's/WebSocketConnection::validateUrl/validateUrl/' >> $H/parse.inc
echo '--- extracted validateUrl ---'; awk '/^void validateUrl/{p=1} p' $H/parse.inc
sed -e 's/^internal import Foundation/import Foundation/' -e '/internal import NitroModules/d' $SW > $H/WebSocketURL.swift
clang++ -std=c++20 -I $H $H/harness.cpp -o $H/cppcheck 2> $E/cpp_build.log || { cat $E/cpp_build.log; exit 1; }
xcrun swiftc $H/main.swift $H/WebSocketURL.swift -o $H/swiftcheck 2> $E/swift_build.log || { cat $E/swift_build.log; exit 1; }
$H/cppcheck $H/urls.txt > $E/cpp.txt 2> $E/cpp_errors.txt
$H/swiftcheck $H/urls.txt > $E/swift.txt
echo "cpp lines: $(wc -l < $E/cpp.txt) swift lines: $(wc -l < $E/swift.txt) urls: $(wc -l < $H/urls.txt)"
echo '--- android | ios | url ---'
awk 'BEGIN{while((getline a < ARGV[1])>0){c[++n]=a}; while((getline b < ARGV[2])>0){s[++m]=b}; i=0; while((getline u < ARGV[3])>0){i++; mark=(c[i]==s[i])?"  ":"MISMATCH"; printf "%-8s android=%s ios=%s [%s]\n", mark, c[i], s[i], u}; exit}' $E/cpp.txt $E/swift.txt $H/urls.txt | tee $E/table.txt
echo "mismatches: $(grep -c '^MISMATCH' $E/table.txt || true)"