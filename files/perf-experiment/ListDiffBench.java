import androidx.recyclerview.widget.DiffUtil;
import androidx.recyclerview.widget.ListUpdateCallback;
import java.lang.management.ManagementFactory;
import java.lang.management.ThreadMXBean;
import java.util.*;

// Java port of HybridListView.applySnapshotUpdate at base (always DiffUtil) and head (prefix fast path).
// Rendering and RecyclerView are excluded; updates go to a ListUpdateCallback as in the PR's own JVM test.
public final class ListDiffBench {
  static final class Desc {
    final String id; final String type; final double version;
    Desc(String id, String type, double version) { this.id = id; this.type = type; this.version = version; }
  }
  static final class Item {
    final Desc descriptor; final long stableId; final int viewType;
    Item(Desc d, long s, int v) { descriptor = d; stableId = s; viewType = v; }
  }
  static final class State {
    List<Item> items = Collections.emptyList();
    long nextItemId = 1_000_000L;
    final Map<String, Integer> viewTypes = new LinkedHashMap<>();
    long sameCalls;
    State() { viewTypes.put("header", 0); viewTypes.put("row", 1); }
  }
  static final class Recorder implements ListUpdateCallback {
    long calls, inserted, removed, moved, changed;
    public void onInserted(int p, int c) { calls++; inserted += c; }
    public void onRemoved(int p, int c) { calls++; removed += c; }
    public void onMoved(int f, int t) { calls++; moved++; }
    public void onChanged(int p, int c, Object o) { calls++; changed += c; }
    String summary() { return "calls=" + calls + " ins=" + inserted + " rem=" + removed + " mov=" + moved + " chg=" + changed; }
  }
  static final class Sim implements ListUpdateCallback {
    final ArrayList<String> ids = new ArrayList<>();
    Sim(List<Item> prev) { for (Item i : prev) ids.add(i.descriptor.id); }
    public void onInserted(int p, int c) { for (int i = 0; i < c; i++) ids.add(p, "?"); }
    public void onRemoved(int p, int c) { for (int i = 0; i < c; i++) ids.remove(p); }
    public void onMoved(int f, int t) { String x = ids.remove(f); ids.add(t, x); }
    public void onChanged(int p, int c, Object o) { }
    boolean matches(Desc[] next) {
      if (ids.size() != next.length) return false;
      for (int i = 0; i < next.length; i++) { String x = ids.get(i); if (!x.equals("?") && !x.equals(next[i].id)) return false; }
      return true;
    }
  }

  static int viewType(State s, String type) {
    Integer v = s.viewTypes.get(type);
    if (v == null) { v = s.viewTypes.size(); s.viewTypes.put(type, v); }
    return v;
  }

  static DiffUtil.Callback callback(final State s, final List<Item> previous, final List<Item> next) {
    return new DiffUtil.Callback() {
      public int getOldListSize() { return previous.size(); }
      public int getNewListSize() { return next.size(); }
      public boolean areItemsTheSame(int o, int n) {
        s.sameCalls++;
        return previous.get(o).descriptor.id.equals(next.get(n).descriptor.id);
      }
      public boolean areContentsTheSame(int o, int n) {
        Desc a = previous.get(o).descriptor, b = next.get(n).descriptor;
        return a.version == b.version && o == n;
      }
    };
  }

  static void applyBase(State s, Desc[] snap, ListUpdateCallback r) {
    final List<Item> previous = s.items;
    Map<String, Item> byId = new LinkedHashMap<>();
    for (Item it : previous) byId.put(it.descriptor.id, it);
    final ArrayList<Item> next = new ArrayList<>(snap.length);
    for (Desc d : snap) {
      Item p = byId.get(d.id);
      long sid = p != null ? p.stableId : s.nextItemId++;
      next.add(new Item(d, sid, viewType(s, d.type)));
    }
    DiffUtil.DiffResult diff = DiffUtil.calculateDiff(callback(s, previous, next));
    s.items = next;
    diff.dispatchUpdatesTo(r);
  }

  static void applyHead(State s, Desc[] snap, ListUpdateCallback r) {
    final List<Item> previous = s.items;
    Map<String, Item> byId = new LinkedHashMap<>();
    for (Item it : previous) byId.put(it.descriptor.id, it);
    int prefix = 0;
    boolean needsDiff = false;
    final ArrayList<Item> next = new ArrayList<>(snap.length);
    for (int index = 0; index < snap.length; index++) {
      Desc d = snap[index];
      Item p = byId.get(d.id);
      if (p != null) {
        Item atIndex = index < previous.size() ? previous.get(index) : null;
        if (index == prefix && atIndex == p) prefix++;
        else needsDiff = true;
      }
      long sid = p != null ? p.stableId : s.nextItemId++;
      next.add(new Item(d, sid, viewType(s, d.type)));
    }
    DiffUtil.DiffResult diff = needsDiff ? DiffUtil.calculateDiff(callback(s, previous, next)) : null;
    s.items = next;
    if (diff != null) {
      diff.dispatchUpdatesTo(r);
    } else {
      if (previous.size() > prefix) r.onRemoved(prefix, previous.size() - prefix);
      if (next.size() > prefix) r.onInserted(prefix, next.size() - prefix);
      int index = 0;
      while (index < prefix) {
        int start = index;
        while (index < prefix && previous.get(index).descriptor.version != next.get(index).descriptor.version) index++;
        if (index > start) r.onChanged(start, index - start, null);
        index++;
      }
    }
  }

  static final class Workload {
    final String name; final List<Item> prev; final Desc[] next; final int reps;
    Workload(String n, Desc[] p, Desc[] x, int reps) { name = n; prev = items(p); next = x; this.reps = reps; }
  }
  static List<Item> items(Desc[] d) {
    ArrayList<Item> l = new ArrayList<>(d.length);
    for (int i = 0; i < d.length; i++) l.add(new Item(d[i], i, d[i].type.equals("header") ? 0 : 1));
    return l;
  }
  static void rows(List<Desc> out, String prefix, int from, int to) { for (int i = from; i < to; i++) out.add(new Desc(prefix + i, "row", 1.0)); }
  static Desc[] arr(List<Desc> l) { return l.toArray(new Desc[0]); }

  static Workload replace() {
    List<Desc> p = new ArrayList<>(); p.add(new Desc("header", "header", 1.0)); rows(p, "a", 0, 1023);
    List<Desc> n = new ArrayList<>(); n.add(new Desc("header", "header", 1.0)); rows(n, "b", 0, 1023);
    return new Workload("replace 1023 rows under kept header (1024 total)", arr(p), arr(n), 5);
  }
  static Workload append() {
    List<Desc> p = new ArrayList<>(); p.add(new Desc("header", "header", 1.0)); rows(p, "a", 0, 1023);
    List<Desc> n = new ArrayList<>(); n.add(new Desc("header", "header", 1.0)); rows(n, "a", 0, 1023); rows(n, "c", 0, 32);
    return new Workload("append 32 rows to 1024", arr(p), arr(n), 200);
  }
  static Workload reorder() {
    List<Desc> p = new ArrayList<>(); p.add(new Desc("header", "header", 1.0)); rows(p, "a", 0, 1023);
    List<Desc> n = new ArrayList<>(); n.add(new Desc("header", "header", 1.0)); n.add(new Desc("a1022", "row", 1.0)); rows(n, "a", 0, 1022);
    return new Workload("reorder: move last row to index 1 (1024 rows, DiffUtil on both)", arr(p), arr(n), 200);
  }

  static final ThreadMXBean MX = ManagementFactory.getThreadMXBean();
  static long sink;

  static void run(boolean head, State s, Workload w, ListUpdateCallback r) {
    s.items = w.prev;
    if (head) applyHead(s, w.next, r); else applyBase(s, w.next, r);
    sink += s.items.size();
  }
  static double sampleCpuNs(boolean head, State s, Workload w, Recorder r) {
    long t0 = MX.getCurrentThreadCpuTime();
    for (int i = 0; i < w.reps; i++) run(head, s, w, r);
    return (MX.getCurrentThreadCpuTime() - t0) / (double) w.reps;
  }
  static double pct(double[] v, double q) { double[] c = v.clone(); Arrays.sort(c); return c[(int) Math.min(c.length - 1, Math.round(q * (c.length - 1)))]; }

  public static void main(String[] args) {
    int pairs = Integer.parseInt(args[0]);
    long seed = Long.parseLong(args[1]);
    Random rnd = new Random(seed);
    if (!MX.isCurrentThreadCpuTimeSupported()) throw new IllegalStateException("no thread CPU time");
    MX.setThreadCpuTimeEnabled(true);
    System.out.println("=== JVM run seed=" + seed + " pairs=" + pairs + " ===");
    for (Workload w : new Workload[] { replace(), append(), reorder() }) {
      State sb = new State(), sh = new State();
      // Correctness + per-op counters (outside timing)
      Sim simB = new Sim(w.prev), simH = new Sim(w.prev);
      Recorder rb = new Recorder(), rh = new Recorder();
      sb.sameCalls = 0; run(false, sb, w, simB); long sameB = sb.sameCalls;
      sh.sameCalls = 0; run(true, sh, w, simH); long sameH = sh.sameCalls;
      run(false, sb, w, rb); run(true, sh, w, rh);
      // Warmup ~2 s wall, alternating arms
      Recorder sinkR = new Recorder();
      long end = System.nanoTime() + 2_000_000_000L;
      while (System.nanoTime() < end) { run(false, sb, w, sinkR); run(true, sh, w, sinkR); }
      double[] b = new double[pairs], h = new double[pairs], ratio = new double[pairs];
      for (int i = 0; i < pairs; i++) {
        if (rnd.nextBoolean()) { b[i] = sampleCpuNs(false, sb, w, sinkR); h[i] = sampleCpuNs(true, sh, w, sinkR); }
        else { h[i] = sampleCpuNs(true, sh, w, sinkR); b[i] = sampleCpuNs(false, sb, w, sinkR); }
        ratio[i] = h[i] / b[i];
      }
      System.out.println("-- " + w.name);
      System.out.printf(Locale.ROOT, "   pairs=%d reps/sample=%d (thread CPU per update, us)%n", pairs, w.reps);
      System.out.printf(Locale.ROOT, "   base: median=%.2f p10=%.2f p90=%.2f%n", pct(b, .5) / 1e3, pct(b, .1) / 1e3, pct(b, .9) / 1e3);
      System.out.printf(Locale.ROOT, "   head: median=%.2f p10=%.2f p90=%.2f%n", pct(h, .5) / 1e3, pct(h, .1) / 1e3, pct(h, .9) / 1e3);
      System.out.printf(Locale.ROOT, "   head/base paired ratio: median=%.4f p10=%.4f p90=%.4f  (change %+.1f%%)%n", pct(ratio, .5), pct(ratio, .1), pct(ratio, .9), (pct(ratio, .5) - 1) * 100);
      System.out.println("   areItemsTheSame calls/update: base=" + sameB + " head=" + sameH + " skipped=" + (sameB - sameH));
      System.out.println("   updates base: " + rb.summary() + " | head: " + rh.summary());
      System.out.println("   final-list check base=" + simB.matches(w.next) + " head=" + simH.matches(w.next));
    }
    System.out.println("(sink " + sink + ")");
  }
}
