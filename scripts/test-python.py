#!/usr/bin/env python3
import json
import subprocess
import urllib.error
import urllib.request

NAMESPACE = "kcd-demo"
ISVC_NAME = "qwen-vllm"


def _kubectl_jsonpath(resource: str, jsonpath: str, namespace: str | None = None) -> str:
    cmd = ["kubectl", "get", resource]
    if namespace:
        cmd.extend(["-n", namespace])
    cmd.extend(["-o", f"jsonpath={jsonpath}"])
    result = subprocess.run(cmd, check=False, capture_output=True, text=True)
    if result.returncode != 0:
        return ""
    return result.stdout.strip()


def _get_ingress_address() -> str:
    checks = [
        ("svc/istio-ingressgateway", "istio-system"),
        ("svc/kourier", "kourier-system"),
    ]
    for svc, ns in checks:
        ip = _kubectl_jsonpath(svc, "{.status.loadBalancer.ingress[0].ip}", ns)
        if ip:
            return ip
        hostname = _kubectl_jsonpath(svc, "{.status.loadBalancer.ingress[0].hostname}", ns)
        if hostname:
            return hostname
    return ""


def main() -> int:
    host = _kubectl_jsonpath(f"isvc/{ISVC_NAME}", "{.status.url}", NAMESPACE)
    host = host.replace("https://", "").replace("http://", "") if host else ""
    ingress_addr = _get_ingress_address()

    if not host or not ingress_addr:
        print("Endpoint not ready. Run ./scripts/wait-isvc-ready.sh and ./scripts/get-endpoint.sh")
        return 1

    payload = {
        "model": "qwen2-5-1-5b-instruct",
        "messages": [
            {"role": "system", "content": "You are a concise Kubernetes assistant."},
            {
                "role": "user",
                "content": "Explain in 3 short bullet points why KServe with vLLM helps LLM serving demos.",
            },
        ],
        "temperature": 0.2,
        "max_tokens": 180,
    }

    req = urllib.request.Request(
        url=f"http://{ingress_addr}/v1/chat/completions",
        data=json.dumps(payload).encode("utf-8"),
        headers={"Content-Type": "application/json", "Host": host},
        method="POST",
    )

    try:
        with urllib.request.urlopen(req, timeout=180) as resp:
            body = resp.read().decode("utf-8")
            print(body)
    except urllib.error.HTTPError as e:
        print(f"HTTP error: {e.code}")
        print(e.read().decode("utf-8", errors="ignore"))
        return 1
    except Exception as e:  # noqa: BLE001
        print(f"Request failed: {e}")
        return 1

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
