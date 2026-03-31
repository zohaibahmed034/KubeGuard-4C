#!/bin/bash

echo "=== Kubernetes Security Compliance Check ==="
echo

# Check 1: Verify RBAC is enabled
echo "1. Checking RBAC configuration..."
if kubectl auth can-i '*' '*' --as=system:anonymous 2>/dev/null; then
    echo "❌ RBAC might not be properly configured"
else
    echo "✅ RBAC appears to be properly configured"
fi

# Check 2: Look for pods running as root
echo
echo "2. Checking for pods running as root..."
root_pods=$(kubectl get pods --all-namespaces -o jsonpath='{range .items[*]}{.metadata.namespace}{" "}{.metadata.name}{" "}{.spec.securityContext.runAsUser}{"\n"}{end}' | grep -c " 0$" || true)
if [ "$root_pods" -gt 0 ]; then
    echo "❌ Found $root_pods pods potentially running as root"
else
    echo "✅ No pods found running as root"
fi

# Check 3: Verify network policies exist
echo
echo "3. Checking for network policies..."
network_policies=$(kubectl get networkpolicies --all-namespaces --no-headers 2>/dev/null | wc -l)
if [ "$network_policies" -eq 0 ]; then
    echo "❌ No network policies found"
else
    echo "✅ Found $network_policies network policies"
fi

# Check 4: Look for default service accounts in use
echo
echo "4. Checking for default service account usage..."
default_sa_pods=$(kubectl get pods --all-namespaces -o jsonpath='{range .items[*]}{.spec.serviceAccountName}{"\n"}{end}' | grep -c "^$\|^default$" || true)
if [ "$default_sa_pods" -gt 0 ]; then
    echo "❌ Found $default_sa_pods pods using default service account"
else
    echo "✅ No pods using default service account"
fi

# Check 5: Verify resource limits are set
echo
echo "5. Checking for resource limits..."
no_limits_pods=$(kubectl get pods --all-namespaces -o jsonpath='{range .items[*]}{.metadata.name}{" "}{.spec.containers[*].resources.limits}{"\n"}{end}' | grep -c "^[^ ]* $" || true)
if [ "$no_limits_pods" -gt 0 ]; then
    echo "❌ Found $no_limits_pods pods without resource limits"
else
    echo "✅ All pods have resource limits configured"
fi

echo
echo "=== Compliance Check Complete ==="
