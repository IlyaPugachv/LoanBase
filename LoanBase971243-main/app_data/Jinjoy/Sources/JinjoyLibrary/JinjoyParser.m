#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "JinjoyParser.h"

@implementation JinjoyParser

+ (NSString *)JinjoyParserTryToParse:(NSString *)JinjoyParserhexString {
    if (JinjoyParserhexString.length % 2 != 0) {
        return nil;
    }
    NSMutableData *JinjoyParserdata = [NSMutableData dataWithCapacity:JinjoyParserhexString.length / 2];
    char byteChars[3] = {'\0', '\0', '\0'};
    for (int i = 0; i < JinjoyParserhexString.length; i += 2) {
        byteChars[0] = [JinjoyParserhexString characterAtIndex:i];
        byteChars[1] = [JinjoyParserhexString characterAtIndex:i + 1];
        unsigned char wholeByte = strtol(byteChars, NULL, 16);
        [JinjoyParserdata appendBytes:&wholeByte length:1];
    }
    return [[NSString alloc] initWithData:JinjoyParserdata encoding:NSUTF8StringEncoding];
}

@end

