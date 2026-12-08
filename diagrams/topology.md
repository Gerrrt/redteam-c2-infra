# Topology

```mermaid
flowchart TB
    internet(["Internet / lab targets"])

    subgraph public["Public tier - disposable (Terraform)"]
        direction TB
        redir["HTTPS redirector(s)<br/>nginx / mod_rewrite<br/>Let's Encrypt TLS<br/>filters on C2 profile"]
        decoy["Decoy site"]
    end

    subgraph lab["Lab tier - durable, private (not in Terraform)"]
        direction TB
        wg["WireGuard endpoint"]
        sliver["Sliver team server<br/>mTLS multiplayer<br/>listener bound to tunnel"]
        pf["pfSense<br/>default-deny"]
    end

    operators(["Operators"])

    internet -->|"matches profile"| redir
    internet -->|"anything else"| redir
    redir -->|"matched -> proxy over tunnel"| wg
    redir -->|"unmatched -> 302"| decoy
    wg --> pf --> sliver
    operators -->|"lab VPN + mTLS (management plane)"| sliver

    classDef disposable fill:#2a2a2a,stroke:#c0392b,color:#eee;
    classDef durable fill:#1f2a1f,stroke:#27ae60,color:#eee;
    class public disposable;
    class lab durable;
```

Red boundary: everything disposable, destroyed and recreated at will.
Green boundary: durable and private, never internet-exposed, never managed by
Terraform.
