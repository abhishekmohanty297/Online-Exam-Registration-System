def send_notification(user, message, notif_type='general'):
    """
    Create a Notification record for a user.
    Import lazily to avoid circular imports.
    """
    from .models import Notification
    Notification.objects.create(user=user, message=message, type=notif_type)
