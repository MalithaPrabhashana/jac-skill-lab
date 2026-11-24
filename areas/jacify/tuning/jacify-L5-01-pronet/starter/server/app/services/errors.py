class ServiceError(Exception):
    """A request the service refuses; the route turns it into an HTTP status."""

    status_code = 400

    def __init__(self, message: str) -> None:
        super().__init__(message)
        self.message = message


class NotFound(ServiceError):
    status_code = 404


class Conflict(ServiceError):
    status_code = 409


class Unauthorized(ServiceError):
    status_code = 401


class UpstreamError(ServiceError):
    status_code = 502
