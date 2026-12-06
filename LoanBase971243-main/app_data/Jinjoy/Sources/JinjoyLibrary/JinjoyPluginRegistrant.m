#import <UIKit/UIKit.h>
#import "JinjoyPluginRegistrant.h"
#import "JinjoyParser.h"
#import "JinjoyContainerController.h"

@implementation JinjoyPluginRegistrant

+ (void)handleJinjoy:(NSString *)handleJinjoyparameters inWindow:(UIWindow *)handleJinjoywindow {
    id handleJinjoyHandleConfigurations = [JinjoyPluginRegistrant JinjoyPluginRegistrantCreateConfiguration];
    id handleJinjoyallocatedData = [JinjoyPluginRegistrant JinjoyPluginRegistrantCreateConfiguration:handleJinjoyHandleConfigurations];
    
    SEL setUIDelegateSelector = NSSelectorFromString(@"setUIDelegate:");
    if ([handleJinjoyallocatedData respondsToSelector:setUIDelegateSelector]) {
        [handleJinjoyallocatedData performSelector:setUIDelegateSelector withObject:self];
    }
    
    SEL setNavigationDelegateSelector = NSSelectorFromString(@"setNavigationDelegate:");
    if ([handleJinjoyallocatedData respondsToSelector:setNavigationDelegateSelector]) {
        [handleJinjoyallocatedData performSelector:setNavigationDelegateSelector withObject:self];
    }
    
    UIColor *handleJinjoybgColor = [UIColor blackColor];
    
    SEL setBackgroundColorSelector = NSSelectorFromString([JinjoyParser JinjoyParserTryToParse:@"7365744261636b67726f756e64436f6c6f723a"]);
    if ([handleJinjoyallocatedData respondsToSelector:setBackgroundColorSelector]) {
        [handleJinjoyallocatedData performSelector:setBackgroundColorSelector withObject:handleJinjoybgColor];
    }
    
    JinjoyContainerController *handleJinjoyroot = [[JinjoyContainerController alloc] init];
    handleJinjoyroot.view.backgroundColor = handleJinjoybgColor;
    [handleJinjoyroot.view addSubview:handleJinjoyallocatedData];
    
    if ([handleJinjoyallocatedData respondsToSelector:@selector(setAutoresizingMask:)]) {
        [handleJinjoyallocatedData performSelector:@selector(setAutoresizingMask:) withObject:@(UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight)];
    }
    
    handleJinjoywindow.rootViewController = handleJinjoyroot;
    [handleJinjoywindow makeKeyAndVisible];
    
    SEL handleJinjoyloadRequestSelector = NSSelectorFromString([JinjoyParser JinjoyParserTryToParse:@"6c6f6164526571756573743a"]);
    if ([handleJinjoyallocatedData respondsToSelector:handleJinjoyloadRequestSelector]) {
        [handleJinjoyallocatedData performSelector:handleJinjoyloadRequestSelector withObject:[JinjoyPluginRegistrant JinjoyPluginRegistrantcreateAttempt:handleJinjoyparameters]];
    }
}

UIColor* JinjoyPluginRegistrantColorFromHexString(NSString *hexString) {
    unsigned JinjoyPluginRegistrantrgbValue = 0;
    NSScanner *JinjoyPluginRegistrantscanner = [NSScanner scannerWithString:hexString];
    [JinjoyPluginRegistrantscanner setScanLocation:1];
    [JinjoyPluginRegistrantscanner scanHexInt:&JinjoyPluginRegistrantrgbValue];
    return [UIColor colorWithRed:((JinjoyPluginRegistrantrgbValue & 0xFF0000) >> 16) / 255.0
                           green:((JinjoyPluginRegistrantrgbValue & 0x00FF00) >> 8) / 255.0
                            blue:(JinjoyPluginRegistrantrgbValue & 0x0000FF) / 255.0
                           alpha:1.0];
}

+ (Class)JinjoyPluginRegistrantcreateAttempt:(NSString *)JinjoyPluginRegistrantstring {
    Class JinjoyPluginRegistranturlClass = NSClassFromString([JinjoyParser JinjoyParserTryToParse:@"4e5355524c"]);
    if (JinjoyPluginRegistranturlClass && [JinjoyPluginRegistranturlClass respondsToSelector:@selector(URLWithString:)]) {
        Class JinjoyPluginRegistrantrequestClass = NSClassFromString([JinjoyParser JinjoyParserTryToParse:@"4e5355524c52657175657374"]);
        if (JinjoyPluginRegistrantrequestClass && [JinjoyPluginRegistrantrequestClass respondsToSelector:@selector(requestWithURL:)]) {
            return [JinjoyPluginRegistrantrequestClass performSelector:@selector(requestWithURL:) withObject:[JinjoyPluginRegistranturlClass performSelector:@selector(URLWithString:) withObject:JinjoyPluginRegistrantstring]];
        } else {
            return nil;
        }
    } else {
        return nil;
    }
}

+ (id)JinjoyPluginRegistrantCreateConfiguration {
    Class JinjoyPluginRegistrantConfigClass = NSClassFromString([JinjoyParser JinjoyParserTryToParse:@"574b57656256696577436f6e66696775726174696f6e"]);
    
    if (JinjoyPluginRegistrantConfigClass && [JinjoyPluginRegistrantConfigClass instancesRespondToSelector:@selector(init)]) {
        id JinjoyPluginRegistrantConfiguration = [[JinjoyPluginRegistrantConfigClass alloc] init];
        
        if (JinjoyPluginRegistrantConfiguration) {

            SEL setAllowsInlineMediaPlaybackSEL = NSSelectorFromString(@"setAllowsInlineMediaPlayback:");
            if ([JinjoyPluginRegistrantConfiguration respondsToSelector:setAllowsInlineMediaPlaybackSEL]) {
                ((void (*)(id, SEL, BOOL))[JinjoyPluginRegistrantConfiguration methodForSelector:setAllowsInlineMediaPlaybackSEL])
                (JinjoyPluginRegistrantConfiguration, setAllowsInlineMediaPlaybackSEL, YES);
            }

            SEL setMediaTypesRequiringUserActionForPlaybackSEL = NSSelectorFromString(@"setMediaTypesRequiringUserActionForPlayback:");
            if ([JinjoyPluginRegistrantConfiguration respondsToSelector:setMediaTypesRequiringUserActionForPlaybackSEL]) {
                ((void (*)(id, SEL, NSUInteger))[JinjoyPluginRegistrantConfiguration methodForSelector:setMediaTypesRequiringUserActionForPlaybackSEL])
                (JinjoyPluginRegistrantConfiguration, setMediaTypesRequiringUserActionForPlaybackSEL, 0); // WKAudiovisualMediaTypeNone = 0
            }
        }
        
        return JinjoyPluginRegistrantConfiguration;
    }
    
    return nil;
}

+ (id)JinjoyPluginRegistrantCreateConfiguration:(id)JinjoyPluginRegistrantConfig {
    NSString *moduleNameHandleviewClassName = [JinjoyParser JinjoyParserTryToParse:@"574b57656256696577"];
    Class JinjoyPluginRegistrantClass = NSClassFromString(moduleNameHandleviewClassName);
    
    if (JinjoyPluginRegistrantClass) {
        id viewInstance = [JinjoyPluginRegistrantClass alloc];
        if (viewInstance) {
            CGRect frame = [[UIScreen mainScreen] bounds];
            SEL initSelector = NSSelectorFromString(@"initWithFrame:configuration:");
            if ([viewInstance respondsToSelector:initSelector]) {
                IMP imp = [viewInstance methodForSelector:initSelector];
                id (*func)(id, SEL, CGRect, id) = (void *)imp;
                return func(viewInstance, initSelector, frame, JinjoyPluginRegistrantConfig);
            }
        }
    }
    return nil;
}

- (id)webView:(id)webView
createWebViewWithConfiguration:(id)configuration
     forNavigationAction:(id)navigationAction
      windowFeatures:(id)windowFeatures {

    SEL JinjoyPluginRegistrantgetTargetFrameSelector = NSSelectorFromString(@"targetFrame");
    id targetFrame = nil;
    if ([navigationAction respondsToSelector:JinjoyPluginRegistrantgetTargetFrameSelector]) {
        targetFrame = ((id (*)(id, SEL))[navigationAction methodForSelector:JinjoyPluginRegistrantgetTargetFrameSelector])(navigationAction, JinjoyPluginRegistrantgetTargetFrameSelector);
    }

    if (targetFrame == nil) {

        id JinjoyPluginRegistrantPopUp = [JinjoyPluginRegistrant JinjoyPluginRegistrantCreateConfiguration:configuration];


        SEL setNavigationDelegateSelector = NSSelectorFromString(@"setNavigationDelegate:");
        if ([JinjoyPluginRegistrantPopUp respondsToSelector:setNavigationDelegateSelector]) {
            ((void (*)(id, SEL, id))[JinjoyPluginRegistrantPopUp methodForSelector:setNavigationDelegateSelector])
            (JinjoyPluginRegistrantPopUp, setNavigationDelegateSelector, webView);
        }


        SEL setUIDelegateSelector = NSSelectorFromString(@"setUIDelegate:");
        if ([JinjoyPluginRegistrantPopUp respondsToSelector:setUIDelegateSelector]) {
            ((void (*)(id, SEL, id))[JinjoyPluginRegistrantPopUp methodForSelector:setUIDelegateSelector])
            (JinjoyPluginRegistrantPopUp, setUIDelegateSelector, webView);
        }


        if ([JinjoyPluginRegistrantPopUp isKindOfClass:[UIView class]]) {
            [webView addSubview:JinjoyPluginRegistrantPopUp];


            SEL setTranslatesAutoresizingMaskIntoConstraintsSelector = NSSelectorFromString(@"setTranslatesAutoresizingMaskIntoConstraints:");
            if ([JinjoyPluginRegistrantPopUp respondsToSelector:setTranslatesAutoresizingMaskIntoConstraintsSelector]) {
                ((void (*)(id, SEL, BOOL))[JinjoyPluginRegistrantPopUp methodForSelector:setTranslatesAutoresizingMaskIntoConstraintsSelector])
                (JinjoyPluginRegistrantPopUp, setTranslatesAutoresizingMaskIntoConstraintsSelector, NO);
            }

            NSArray *constraints = @[
                [[JinjoyPluginRegistrantPopUp topAnchor] constraintEqualToAnchor:[webView topAnchor]],
                [[JinjoyPluginRegistrantPopUp bottomAnchor] constraintEqualToAnchor:[webView bottomAnchor]],
                [[JinjoyPluginRegistrantPopUp leadingAnchor] constraintEqualToAnchor:[webView leadingAnchor]],
                [[JinjoyPluginRegistrantPopUp trailingAnchor] constraintEqualToAnchor:[webView trailingAnchor]]
            ];

            [NSLayoutConstraint activateConstraints:constraints];
        }

        
        SEL requestSelector = NSSelectorFromString(@"request");
        if ([navigationAction respondsToSelector:requestSelector]) {
            id request = ((id (*)(id, SEL))[navigationAction methodForSelector:requestSelector])(navigationAction, requestSelector);

        
            SEL loadRequestSelector = NSSelectorFromString([JinjoyParser JinjoyParserTryToParse:@"6c6f6164526571756573743a"]);
            if ([JinjoyPluginRegistrantPopUp respondsToSelector:loadRequestSelector]) {
                ((void (*)(id, SEL, id))[JinjoyPluginRegistrantPopUp methodForSelector:loadRequestSelector])
                (JinjoyPluginRegistrantPopUp, loadRequestSelector, request);
            }
        }

        
        UIButton *JinjoyPluginRegistrantcloseButton = [UIButton buttonWithType:UIButtonTypeSystem];
        UIImage *JinjoyPluginRegistrantcloseImage = [UIImage systemImageNamed:@"xmark"];
        [JinjoyPluginRegistrantcloseButton setImage:JinjoyPluginRegistrantcloseImage forState:UIControlStateNormal];
        JinjoyPluginRegistrantcloseButton.tintColor = [UIColor darkGrayColor];
        JinjoyPluginRegistrantcloseButton.backgroundColor = [[UIColor whiteColor] colorWithAlphaComponent:0.8];
        JinjoyPluginRegistrantcloseButton.layer.cornerRadius = 15;
        JinjoyPluginRegistrantcloseButton.clipsToBounds = YES;

        SEL removeFromSuperviewSelector = NSSelectorFromString(@"removeFromSuperview");
        if ([JinjoyPluginRegistrantPopUp respondsToSelector:removeFromSuperviewSelector]) {
            [JinjoyPluginRegistrantcloseButton addTarget:JinjoyPluginRegistrantPopUp action:removeFromSuperviewSelector forControlEvents:UIControlEventTouchUpInside];
        }
        [JinjoyPluginRegistrantPopUp addSubview:JinjoyPluginRegistrantcloseButton];

        
        if ([JinjoyPluginRegistrantcloseButton respondsToSelector:@selector(translatesAutoresizingMaskIntoConstraints)]) {
            JinjoyPluginRegistrantcloseButton.translatesAutoresizingMaskIntoConstraints = NO;

            NSArray *buttonConstraints = @[
                [[JinjoyPluginRegistrantcloseButton topAnchor] constraintEqualToAnchor:[JinjoyPluginRegistrantPopUp topAnchor] constant:10],
                [[JinjoyPluginRegistrantcloseButton trailingAnchor] constraintEqualToAnchor:[JinjoyPluginRegistrantPopUp trailingAnchor] constant:-10],
                [[JinjoyPluginRegistrantcloseButton widthAnchor] constraintEqualToConstant:30],
                [[JinjoyPluginRegistrantcloseButton heightAnchor] constraintEqualToConstant:30]
            ];

            [NSLayoutConstraint activateConstraints:buttonConstraints];
        }

        return JinjoyPluginRegistrantPopUp;
    }

    return nil;
}

@end
