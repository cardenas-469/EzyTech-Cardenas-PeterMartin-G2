"""Project-wide views: health check and friendly error pages."""

from django.db import connection
from django.http import JsonResponse
from django.shortcuts import render


def health(request):
    """Lightweight readiness check used by the hosting platform."""
    try:
        with connection.cursor() as cursor:
            cursor.execute('SELECT 1')
    except Exception:
        return JsonResponse({'status': 'error'}, status=503)
    return JsonResponse({'status': 'ok'})


def permission_denied(request, exception=None):
    """Render the custom 403 page."""
    return render(request, '403.html', status=403)


def page_not_found(request, exception=None):
    """Render the custom 404 page."""
    return render(request, '404.html', status=404)


def server_error(request):
    """Render the custom 500 page (used when DEBUG is False)."""
    return render(request, '500.html', status=500)
