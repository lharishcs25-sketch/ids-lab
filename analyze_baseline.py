#!/usr/bin/env python3
"""Baseline traffic analysis for Project 8 (lab captures only).
Usage: python3 scripts/analyze_baseline.py captures/baseline.pcapng   (or a packets .csv)
Outputs in results/: baseline_summary.txt, flow_features.csv, services.png"""
import io, os, subprocess, sys
import pandas as pd

FIELDS = ["frame.time_epoch","ip.src","ip.dst","tcp.srcport","tcp.dstport",
          "udp.srcport","udp.dstport","frame.len","tls.handshake.type"]
SERVICES = {80:"HTTP",443:"HTTPS/TLS",53:"DNS",22:"SSH"}
PLAIN = {"HTTP","DNS"}

def load(path):
    if path.endswith(".csv"):
        return pd.read_csv(path)
    cmd = ["tshark","-r",path,"-T","fields","-E","separator=,","-E","header=y","-E","occurrence=f"]
    for f in FIELDS: cmd += ["-e", f]
    return pd.read_csv(io.StringIO(subprocess.run(cmd,capture_output=True,text=True,check=True).stdout))

def main(path):
    os.makedirs("results", exist_ok=True)
    raw = load(path)
    non_ip = int(raw["ip.src"].isna().sum())            # ARP etc.
    df = raw.dropna(subset=["ip.src","ip.dst"]).copy()
    df["sport"] = df["tcp.srcport"].fillna(df["udp.srcport"]).fillna(0).astype(int)
    df["dport"] = df["tcp.dstport"].fillna(df["udp.dstport"]).fillna(0).astype(int)
    df["proto"] = df["tcp.srcport"].notna().map({True:"tcp",False:"udp"})
    df["service"] = [SERVICES.get(d) or SERVICES.get(s) or "Other" for s,d in zip(df.sport,df.dport)]
    df["class"] = df["service"].map(lambda s: "plaintext" if s in PLAIN else ("encrypted" if s in SERVICES.values() else "other"))
    out = []
    dur = df["frame.time_epoch"].max() - df["frame.time_epoch"].min()
    out.append(f"Capture: {len(raw)} packets ({non_ip} non-IP e.g. ARP), {dur:.0f} s, {df['frame.len'].sum()} bytes")
    svc = df.groupby("service").agg(packets=("frame.len","size"), bytes=("frame.len","sum"))
    svc["pct_packets"] = (100*svc.packets/svc.packets.sum()).round(1)
    out += ["\n== Packets by service ==", svc.sort_values("packets",ascending=False).to_string()]
    cls = df.groupby("class")["frame.len"].agg(["size","sum"]).rename(columns={"size":"packets","sum":"bytes"})
    out += ["\n== Plaintext vs encrypted ==", cls.to_string()]
    pairs = df.groupby(["ip.src","ip.dst"]).size().sort_values(ascending=False).head(5)
    out += ["\n== Top talkers (src -> dst, packets) ==", pairs.to_string()]
    hello = int((pd.to_numeric(df["tls.handshake.type"],errors="coerce")==1).sum()) if "tls.handshake.type" in df else 0
    out.append(f"\nTLS Client Hello packets: {hello}")
    df["a"] = df["ip.src"]+":"+df.sport.astype(str); df["b"] = df["ip.dst"]+":"+df.dport.astype(str)
    df["flow"] = [ "|".join(sorted([x,y]))+"|"+p for x,y,p in zip(df.a,df.b,df.proto)]
    df = df.sort_values("frame.time_epoch")
    fl = df.groupby("flow").agg(service=("service","first"), cls=("class","first"), packets=("frame.len","size"),
        bytes=("frame.len","sum"), start=("frame.time_epoch","min"), end=("frame.time_epoch","max"))
    fl["duration_s"] = (fl.end-fl.start).round(4)
    fl["mean_iat_s"] = (fl.duration_s/(fl.packets-1).clip(lower=1)).round(4)
    fl.drop(columns=["start","end"]).to_csv("results/flow_features.csv")
    thr = fl.bytes.mean()+3*fl.bytes.std()
    unusual = fl[fl.bytes>thr]
    out.append(f"\nFlows: {len(fl)} | mean bytes/flow {fl.bytes.mean():.0f} | 3-sigma threshold {thr:.0f} | unusual flows: {len(unusual)}")
    if len(unusual): out.append(unusual[["service","packets","bytes","duration_s"]].to_string())
    text = "\n".join(out); print(text)
    open("results/baseline_summary.txt","w").write(text+"\n")
    try:
        import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
        s = svc.sort_values("packets",ascending=False)
        ax = s.packets.plot.bar(color="#0B5CAB", figsize=(6,3.5)); ax.set_ylabel("Packets"); ax.set_title("Baseline traffic by service")
        plt.tight_layout(); plt.savefig("results/services.png",dpi=150)
    except Exception as e: print("(chart skipped:", e, ")")

if __name__ == "__main__":
    if len(sys.argv)<2: sys.exit(__doc__)
    main(sys.argv[1])
