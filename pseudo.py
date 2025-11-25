import requests
from concurrent.futures import ThreadPoolExecutor, as_completed
import time

class ConcurrentPoster:
    """
    A utility class for sending multiple HTTP POST requests concurrently.
    Useful for load-testing, automation, or parallel API interactions.
    """

    def send_parallel_posts(
        self,
        url: str,
        headers: dict,
        data: dict,
        count: int,
        max_workers: int,
        timeout: int = 10,
        throttle: float = 0.0
    ):
        """
        Sends 'count' POST requests to the specified URL concurrently.
        Returns a list of dictionaries containing:
        - request index
        - HTTP status code
        - response snippet
        - elapsed time

        :param url: Target URL for the POST requests
        :param headers: HTTP headers to include
        :param data: Payload sent with each POST
        :param count: Number of requests to send
        :param max_workers: Maximum number of parallel threads
        :param timeout: Request timeout in seconds
        :param throttle: Optional delay before each request
        """
        session = requests.Session()

        def do_post(i):
            payload = dict(data)

            if throttle > 0:
                time.sleep(throttle)

            try:
                response = session.post(url, data=payload, headers=headers, timeout=timeout)
                return {
                    "index": i,
                    "status_code": response.status_code,
                    "text": response.text[:500],
                    "elapsed": response.elapsed.total_seconds(),
                }
            except Exception as e:
                return {
                    "index": i,
                    "status_code": None,
                    "text": f"EXCEPTION: {e}",
                    "elapsed": None,
                }

        results = []
        workers = min(max_workers, count)

        with ThreadPoolExecutor(max_workers=workers) as executor:
            futures = {executor.submit(do_post, i): i for i in range(count)}
            for future in as_completed(futures):
                results.append(future.result())

        results.sort(key=lambda r: r["index"])
        return results