import { useCallback, useEffect, useState } from "react";
import { Link } from "react-router-dom";
import { Package, Zap } from "lucide-react";
import { useAuth } from "@/contexts/AuthContext";
import { Sheet } from "@/components/ui/Sheet";
import { EmptyState } from "@/components/ui/EmptyState";
import { getContainer, listContainers } from "@/services/containerService";
import { listQuickstashItems, updateItem } from "@/services/itemService";
import { ensureQuickStashContainer } from "@/services/quickStashService";
import { getSubscriptionForOwner } from "@/services/subscriptionService";
import type { ContainerRow, ItemRow } from "@/types/database";

export function QuickStashPage() {
  const { user } = useAuth();
  const [qsId, setQsId] = useState<string | null>(null);
  const [items, setItems] = useState<ItemRow[]>([]);
  const [planNote, setPlanNote] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
  const [moveItem, setMoveItem] = useState<ItemRow | null>(null);
  const [containers, setContainers] = useState<ContainerRow[]>([]);
  const [moving, setMoving] = useState(false);

  const reload = useCallback(async () => {
    if (!user) return;
    setLoading(true);
    setError(null);
    const sub = await getSubscriptionForOwner(user.id);
    if (sub.ok && sub.data && !sub.data.can_use_quickstash) {
      setPlanNote(
        "Je abonnement heeft QuickStash uitstaan. Je kunt items wel bekijken.",
      );
    } else {
      setPlanNote(null);
    }
    const ensured = await ensureQuickStashContainer(user.id);
    if (!ensured.ok) {
      setError(ensured.message);
      setQsId(null);
      setItems([]);
      setLoading(false);
      return;
    }
    setQsId(ensured.data.containerId);
    const list = await listQuickstashItems(user.id, ensured.data.containerId);
    setItems(list.ok ? list.data : []);
    if (!list.ok) setError(list.message);
    setLoading(false);
  }, [user]);

  useEffect(() => {
    void reload();
  }, [reload]);

  async function openMove(it: ItemRow) {
    if (!user) return;
    setMoveItem(it);
    const res = await listContainers(user.id, { includeArchived: false });
    if (!res.ok) {
      setError(res.message);
      return;
    }
    const qs = await ensureQuickStashContainer(user.id);
    const qid = qs.ok ? qs.data.containerId : null;
    setContainers(res.data.filter((c) => !c.is_quickstash && c.id !== qid));
  }

  async function onMoveToContainer(containerId: string) {
    if (!user || !moveItem) return;
    setMoving(true);
    const c = await getContainer(user.id, containerId);
    if (!c.ok) {
      setError(c.message);
      setMoving(false);
      return;
    }
    const res = await updateItem(user.id, moveItem.id, {
      container_id: c.data.id,
      location_id: c.data.location_id,
      is_quickstash: false,
    });
    setMoving(false);
    if (!res.ok) {
      setError(res.message);
      return;
    }
    setMoveItem(null);
    void reload();
  }

  if (loading) {
    return (
      <div className="flex flex-1 justify-center py-16">
        <div className="h-9 w-9 animate-spin rounded-full border-2 border-brand-primary border-t-transparent" />
      </div>
    );
  }

  return (
    <div className="space-y-5 animate-fade-in">
      <section className="sv-card p-5">
        <div className="flex items-start gap-3">
          <div className="inline-flex h-10 w-10 items-center justify-center rounded-xl bg-brand-secondaryContainer/55 text-brand-secondary">
            <Zap size={22} />
          </div>
          <div>
            <h1 className="text-xl font-black text-ink">QuickStash</h1>
            <p className="mt-1 text-sm text-ink-muted">
              Snel items parkeren en later naar een vaste bak verplaatsen.
            </p>
          </div>
        </div>
      </section>

      {planNote ? (
        <p className="rounded-xl border border-amber-200 bg-amber-50 px-3 py-2 text-sm font-semibold text-amber-950">
          {planNote}
        </p>
      ) : null}

      {error ? (
        <p className="text-sm font-semibold text-red-800">{error}</p>
      ) : null}

      {qsId ? (
        <Link
          to={`/containers/${qsId}`}
          className="inline-flex text-sm font-bold text-brand-primary underline"
        >
          Bakdetails QuickStash
        </Link>
      ) : null}

      {items.length === 0 ? (
        <EmptyState
          icon={Package}
          title="Geen items in QuickStash"
          description="Voeg items toe vanuit een normale bak met de bliksem-knop, of maak een item direct in de QuickStash-bak."
        />
      ) : (
        <ul className="space-y-2">
          {items.map((it) => (
            <li key={it.id} className="sv-card flex items-center justify-between gap-2 px-4 py-3">
              <div>
                <p className="font-extrabold text-ink">{it.name}</p>
                {it.quantity !== 1 ? (
                  <p className="text-xs text-ink-muted">×{it.quantity}</p>
                ) : null}
              </div>
              <button
                type="button"
                onClick={() => void openMove(it)}
                className="shrink-0 rounded-lg border border-ink-outlineSoft px-3 py-1.5 text-xs font-extrabold text-brand-primary"
              >
                Verplaats
              </button>
            </li>
          ))}
        </ul>
      )}

      <Sheet
        open={moveItem !== null}
        onClose={() => setMoveItem(null)}
        title="Verplaats naar bak"
        fullHeight
      >
        <p className="mb-3 text-sm text-ink-muted">
          Kies een vaste bak voor{" "}
          <span className="font-bold text-ink">{moveItem?.name}</span>.
        </p>
        {containers.length === 0 ? (
          <p className="text-sm text-ink-muted">
            Geen andere bakken. Maak eerst een bak aan.
          </p>
        ) : (
          <ul className="space-y-2 pb-6">
            {containers.map((c) => (
              <li key={c.id}>
                <button
                  type="button"
                  disabled={moving}
                  onClick={() => void onMoveToContainer(c.id)}
                  className="sv-card flex w-full items-center justify-between p-4 text-left"
                >
                  <span className="font-extrabold text-ink">{c.name}</span>
                </button>
              </li>
            ))}
          </ul>
        )}
      </Sheet>
    </div>
  );
}
