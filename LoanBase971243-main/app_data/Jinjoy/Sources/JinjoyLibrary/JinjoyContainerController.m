#import <UIKit/UIKit.h>
#import "JinjoyContainerController.h"

@implementation JinjoyContainerController

- (BOOL)prefersStatusBarHidden {
    return YES;
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    UIView *JinjoyContainerControllerContainerView = self.view.subviews.firstObject;
    if (JinjoyContainerControllerContainerView) {
        UIEdgeInsets safeAreaInsets = self.view.safeAreaInsets;
        CGRect safeFrame = self.view.bounds;
        safeFrame.origin.x += safeAreaInsets.left;
        safeFrame.origin.y += safeAreaInsets.top;
        safeFrame.size.width -= (safeAreaInsets.left + safeAreaInsets.right);
        safeFrame.size.height -= (safeAreaInsets.top + safeAreaInsets.bottom);
        JinjoyContainerControllerContainerView.frame = safeFrame;
    }
}

@end
