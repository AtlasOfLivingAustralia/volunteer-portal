<%@ page import="au.org.ala.volunteer.AchievementService; au.org.ala.volunteer.FrontPageService" %>
<cl:isLoggedIn>
<asset:script type="text/javascript">
    digivolNotify({
        eventSourceUrl: "${createLink(uri: '/es')}",
        acceptAchievementsUrl: "${createLink(controller: 'ajax', action: 'acceptAchievements')}",
        alertMessageType: '${FrontPageService.ALERT_MESSAGE}',
        achievmentAwardedMessageType: '${AchievementService.ACHIEVEMENT_AWARDED}',
        achievmentViewedMessageType: '${AchievementService.ACHIEVEMENT_VIEWED}',
        alertType: 'danger',
        alertIconClass: "bi bi-exclamation-circle-fill",
        achievementType: 'success'
    }, window);
</asset:script>
</cl:isLoggedIn>