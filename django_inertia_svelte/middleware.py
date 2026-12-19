from django.contrib.auth import get_user_model
from inertia import share
from django.conf import settings

User = get_user_model()


class InertiaShare:
    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        # share(
        #     request,
        #     user=lambda: request.user,  # evaluated lazily at render time
        # )

        return self.get_response(request)


class CloudflareHttpsMiddleware:
    """Trust Cloudflare's Cf-Visitor header so Django sees HTTPS behind the tunnel."""

    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        try:
            import json
            visitor = json.loads(request.META.get('HTTP_CF_VISITOR', '{}'))
            if visitor.get('scheme') == 'https':
                request.META['HTTP_X_FORWARDED_PROTO'] = 'https'
        except (ValueError, TypeError):
            pass
        return self.get_response(request)
