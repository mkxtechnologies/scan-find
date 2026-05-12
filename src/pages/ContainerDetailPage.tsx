import { useCallback, useEffect, useState } from "react";
import { Link, useParams } from "react-router-dom";
import {
  MapPin,
  Package,
  Pencil,
  Plus,
  Tag as TagIcon,
  Trash2,
  Zap,
} from "lucide-react";
import { useAuth } from "@/contexts/AuthContext";
import { Sheet } from "@/components/ui/Sheet";
import {
  getContainer,
  setContainerArchived,
  updateContainer,
} from "@/services/containerService";
import {
  createItem,
  deleteItem,
  listItemsInContainer,
  updateItem,
} from "@/services/itemService";
import { ensureQuickStashContainer } from "@/services/quickStashService";
import {
  addTagLink,
  listTagLinksForEntity,
  listTags,
  removeTagLink,
} from "@/services/tagService";
import type { ContainerRow, ItemRow, TagLinkRow, TagRow } from "@/types/database";

export function ContainerDetailPage() {
  const { id } = useParams<{ id: string }>();
  const { user } = useAuth();

  const [container, setContainer] = useState<ContainerRow | null>(null);
  const [items, setItems] = useState<ItemRow[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);

  const [editContainerOpen, setEditContainerOpen] = useState(false);
  const [cName, setCName] = useState("");
  const [cZone, setCZone] = useState("");
  const [cDesc, setCDesc] = useState("");
  const [cQr, setCQr] = useState("");
  const [savingC, setSavingC] = useState(false);

  const [itemSheet, setItemSheet] = useState<"add" | "edit" | null>(null);
  const [editTarget, setEditTarget] = useState<ItemRow | null>(null);
  const [iName, setIName] = useState("");
  const [iQty, setIQty] = useState(1);
  const [iDesc, setIDesc] = useState("");
  const [savingI, setSavingI] = useState(false);

  const [tagItem, setTagItem] = useState<ItemRow | null>(null);
  const [allTags, setAllTags] = useState<TagRow[]>([]);
  const [itemLinks, setItemLinks] = useState<TagLinkRow[]>([]);
  const [tagBusy, setTagBusy] = useState(false);

  const reload = useCallback(async () => {
    if (!user || !id) return;
    setLoading(true);
    const cr = await getContainer(user.id, id);
    if (!cr.ok) {
      setError(cr.message);
      setContainer(null);
      setItems([]);
      setLoading(false);
      return;
    }
    setContainer(cr.data);
    setCName(cr.data.name);
    setCZone(cr.data.zone ?? "");
    setCDesc(cr.data.description ?? "");
    setCQr(cr.data.qr_code ?? "");
    setError(null);
    const ir = await listItemsInContainer(user.id, id);
    setItems(ir.ok ? ir.data : []);
    if (!ir.ok) setError(ir.message);
    setLoading(false);
  }, [user, id]);

  useEffect(() => {
    void reload();
  }, [reload]);

  async function onSaveContainer(e: React.FormEvent) {
    e.preventDefault();
    if (!user || !id) return;
    setSavingC(true);
    const res = await updateContainer(user.id, id, {
      name: cName,
      zone: cZone || null,
      description: cDesc || null,
      qr_code: cQr.trim() || null,
    });
    setSavingC(false);
    if (!res.ok) {
      setError(res.message);
      return;
    }
    setContainer(res.data);
    setEditContainerOpen(false);
  }

  async function onArchive() {
    if (!user || !id || !container) return;
    if (!window.confirm("Deze bak archiveren?")) return;
    const res = await setContainerArchived(user.id, id, true);
    if (!res.ok) {
      setError(res.message);
      return;
    }
    void reload();
  }

  function openAddItem() {
    setEditTarget(null);
    setIName("");
    setIQty(1);
    setIDesc("");
    setItemSheet("add");
  }

  function openEditItem(it: ItemRow) {
    setEditTarget(it);
    setIName(it.name);
    setIQty(it.quantity);
    setIDesc(it.description ?? "");
    setItemSheet("edit");
  }

  async function onSaveItem(e: React.FormEvent) {
    e.preventDefault();
    if (!user || !id || !container) return;
    setSavingI(true);
    if (itemSheet === "add") {
      const res = await createItem(user.id, {
        containerId: id,
        locationId: container.location_id,
        name: iName,
        quantity: iQty,
        description: iDesc || null,
        isQuickstash: container.is_quickstash,
      });
      setSavingI(false);
      if (!res.ok) {
        setError(res.message);
        return;
      }
    } else if (itemSheet === "edit" && editTarget) {
      const res = await updateItem(user.id, editTarget.id, {
        name: iName,
        quantity: iQty,
        description: iDesc || null,
      });
      setSavingI(false);
      if (!res.ok) {
        setError(res.message);
        return;
      }
    }
    setItemSheet(null);
    void reload();
  }

  async function onDeleteItem(it: ItemRow) {
    if (!user) return;
    if (!window.confirm(`“${it.name}” verwijderen?`)) return;
    const res = await deleteItem(user.id, it.id);
    if (!res.ok) {
      setError(res.message);
      return;
    }
    void reload();
  }

  async function onSendToQuickstash(it: ItemRow) {
    if (!user || !container) return;
    setError(null);
    const qs = await ensureQuickStashContainer(user.id);
    if (!qs.ok) {
      setError(qs.message);
      return;
    }
    const qc = await getContainer(user.id, qs.data.containerId);
    if (!qc.ok) {
      setError(qc.message);
      return;
    }
    const res = await updateItem(user.id, it.id, {
      container_id: qc.data.id,
      location_id: qc.data.location_id,
      is_quickstash: true,
    });
    if (!res.ok) {
      setError(res.message);
      return;
    }
    void reload();
  }

  async function openTagSheet(it: ItemRow) {
    if (!user) return;
    setTagItem(it);
    setTagBusy(true);
    const [tags, links] = await Promise.all([
      listTags(user.id),
      listTagLinksForEntity(user.id, "item", it.id),
    ]);
    setTagBusy(false);
    if (tags.ok) setAllTags(tags.data);
    if (links.ok) setItemLinks(links.data);
  }

  async function toggleTagOnItem(tag: TagRow) {
    if (!user || !tagItem) return;
    const existing = itemLinks.find((l) => l.tag_id === tag.id);
    setTagBusy(true);
    if (existing) {
      const res = await removeTagLink(user.id, existing.id);
      if (!res.ok) setError(res.message);
      else
        setItemLinks((prev) => prev.filter((l) => l.id !== existing.id));
    } else {
      const addRes = await addTagLink(user.id, tag.id, "item", tagItem.id);
      if (!addRes.ok) setError(addRes.message);
      else setItemLinks((prev) => [...prev, addRes.data]);
    }
    setTagBusy(false);
  }

  if (loading) {
    return (
      <div className="flex flex-1 justify-center py-16">
        <div className="h-9 w-9 animate-spin rounded-full border-2 border-brand-primary border-t-transparent" />
      </div>
    );
  }

  if (error || !container) {
    return (
      <div className="space-y-3">
        <p className="text-sm font-semibold text-red-800">{error}</p>
        <Link to="/containers" className="sv-btn-outline inline-flex">
          Terug naar bakken
        </Link>
      </div>
    );
  }

  return (
    <div className="space-y-5 animate-fade-in">
      <section className="sv-card p-5">
        <div className="flex items-start justify-between gap-2">
          <div className="min-w-0">
            <h1 className="text-xl font-black text-ink">{container.name}</h1>
            {container.description ? (
              <p className="mt-2 text-sm text-ink-muted">{container.description}</p>
            ) : null}
            <div className="mt-3 flex flex-wrap gap-2 text-xs font-semibold text-ink-muted">
              {container.qr_code ? (
                <span className="sv-chip font-mono text-[10px]">
                  QR: {container.qr_code}
                </span>
              ) : null}
              {container.is_quickstash ? (
                <span className="sv-chip-selected">QuickStash</span>
              ) : null}
            </div>
          </div>
          <button
            type="button"
            onClick={() => setEditContainerOpen(true)}
            className="inline-flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border border-ink-outlineSoft text-brand-primary"
            aria-label="Bak bewerken"
          >
            <Pencil size={18} />
          </button>
        </div>
        <div className="mt-4 flex flex-wrap gap-2">
          <Link
            to={`/locations/${container.location_id}`}
            className="sv-btn-outline inline-flex flex-1 min-w-[120px] justify-center text-sm"
          >
            <MapPin size={16} />
            Locatie
          </Link>
          {!container.is_archived ? (
            <button
              type="button"
              onClick={onArchive}
              className="sv-btn-ghost text-sm text-red-800"
            >
              Archiveren
            </button>
          ) : null}
        </div>
      </section>

      <section>
        <div className="mb-2 flex items-center justify-between gap-2">
          <div className="flex items-center gap-2">
            <Package size={18} className="text-brand-primary" />
            <p className="text-[13px] font-extrabold text-ink">Items</p>
          </div>
          {!container.is_archived ? (
            <button
              type="button"
              onClick={openAddItem}
              className="inline-flex items-center gap-1 rounded-lg bg-brand-primaryContainer/25 px-2.5 py-1.5 text-xs font-extrabold text-brand-primary"
            >
              <Plus size={16} />
              Item
            </button>
          ) : null}
        </div>
        {items.length === 0 ? (
          <p className="text-sm text-ink-muted">Nog geen items in deze bak.</p>
        ) : (
          <ul className="space-y-2">
            {items.map((it) => (
              <li key={it.id} className="sv-card px-3 py-3">
                <div className="flex items-start justify-between gap-2">
                  <div className="min-w-0">
                    <p className="font-extrabold text-ink">{it.name}</p>
                    {it.quantity !== 1 ? (
                      <p className="text-xs text-ink-muted">Aantal: {it.quantity}</p>
                    ) : null}
                    {it.is_quickstash ? (
                      <span className="mt-1 inline-block text-[10px] font-bold uppercase text-brand-secondary">
                        QuickStash
                      </span>
                    ) : null}
                  </div>
                  {!container.is_archived ? (
                    <div className="flex shrink-0 gap-1">
                      {!container.is_quickstash ? (
                        <button
                          type="button"
                          title="Naar QuickStash"
                          onClick={() => void onSendToQuickstash(it)}
                          className="inline-flex h-9 w-9 items-center justify-center rounded-lg text-brand-secondary hover:bg-brand-secondaryContainer/40"
                        >
                          <Zap size={16} />
                        </button>
                      ) : null}
                      <button
                        type="button"
                        title="Tags"
                        onClick={() => void openTagSheet(it)}
                        className="inline-flex h-9 w-9 items-center justify-center rounded-lg text-ink-muted hover:bg-surface-low"
                      >
                        <TagIcon size={16} />
                      </button>
                      <button
                        type="button"
                        title="Bewerken"
                        onClick={() => openEditItem(it)}
                        className="inline-flex h-9 w-9 items-center justify-center rounded-lg text-ink-muted hover:bg-surface-low"
                      >
                        <Pencil size={16} />
                      </button>
                      <button
                        type="button"
                        title="Verwijderen"
                        onClick={() => void onDeleteItem(it)}
                        className="inline-flex h-9 w-9 items-center justify-center rounded-lg text-red-700 hover:bg-red-50"
                      >
                        <Trash2 size={16} />
                      </button>
                    </div>
                  ) : null}
                </div>
              </li>
            ))}
          </ul>
        )}
      </section>

      <Sheet
        open={editContainerOpen}
        onClose={() => setEditContainerOpen(false)}
        title="Bak bewerken"
        fullHeight
      >
        <form onSubmit={onSaveContainer} className="space-y-4 pb-6">
          <div>
            <label className="sv-label" htmlFor="ec-name">
              Naam
            </label>
            <input
              id="ec-name"
              className="sv-input"
              value={cName}
              onChange={(e) => setCName(e.target.value)}
              required
            />
          </div>
          <div>
            <label className="sv-label" htmlFor="ec-zone">
              Zone
            </label>
            <input
              id="ec-zone"
              className="sv-input"
              value={cZone}
              onChange={(e) => setCZone(e.target.value)}
            />
          </div>
          <div>
            <label className="sv-label" htmlFor="ec-qr">
              QR-code (uniek)
            </label>
            <input
              id="ec-qr"
              className="sv-input font-mono text-sm"
              value={cQr}
              onChange={(e) => setCQr(e.target.value)}
            />
          </div>
          <div>
            <label className="sv-label" htmlFor="ec-desc">
              Beschrijving
            </label>
            <textarea
              id="ec-desc"
              className="sv-input min-h-[88px]"
              value={cDesc}
              onChange={(e) => setCDesc(e.target.value)}
            />
          </div>
          <button type="submit" disabled={savingC} className="sv-btn-primary w-full">
            {savingC ? "Opslaan…" : "Opslaan"}
          </button>
        </form>
      </Sheet>

      <Sheet
        open={itemSheet !== null}
        onClose={() => setItemSheet(null)}
        title={itemSheet === "add" ? "Nieuw item" : "Item bewerken"}
        fullHeight
      >
        <form onSubmit={onSaveItem} className="space-y-4 pb-6">
          <div>
            <label className="sv-label" htmlFor="ei-name">
              Naam
            </label>
            <input
              id="ei-name"
              className="sv-input"
              value={iName}
              onChange={(e) => setIName(e.target.value)}
              required
            />
          </div>
          <div>
            <label className="sv-label" htmlFor="ei-qty">
              Aantal
            </label>
            <input
              id="ei-qty"
              type="number"
              min={1}
              className="sv-input"
              value={iQty}
              onChange={(e) => setIQty(Number(e.target.value) || 1)}
            />
          </div>
          <div>
            <label className="sv-label" htmlFor="ei-desc">
              Beschrijving
            </label>
            <textarea
              id="ei-desc"
              className="sv-input min-h-[80px]"
              value={iDesc}
              onChange={(e) => setIDesc(e.target.value)}
            />
          </div>
          <button type="submit" disabled={savingI} className="sv-btn-primary w-full">
            {savingI ? "Opslaan…" : "Opslaan"}
          </button>
        </form>
      </Sheet>

      <Sheet
        open={tagItem !== null}
        onClose={() => setTagItem(null)}
        title={tagItem ? `Tags — ${tagItem.name}` : "Tags"}
      >
        {tagBusy && allTags.length === 0 ? (
          <p className="py-6 text-center text-sm text-ink-muted">Laden…</p>
        ) : allTags.length === 0 ? (
          <p className="py-4 text-sm text-ink-muted">
            Nog geen tags. Maak tags aan onder het menu Tags.
          </p>
        ) : (
          <ul className="space-y-2 pb-4">
            {allTags.map((tag) => {
              const on = itemLinks.some((l) => l.tag_id === tag.id);
              return (
                <li key={tag.id}>
                  <button
                    type="button"
                    disabled={tagBusy}
                    onClick={() => void toggleTagOnItem(tag)}
                    className={`flex w-full items-center justify-between rounded-xl border px-3 py-3 text-left text-sm font-bold transition ${
                      on
                        ? "border-brand-secondary bg-brand-secondaryContainer/45 text-brand-secondary"
                        : "border-ink-outlineSoft bg-surface-lowest text-ink"
                    }`}
                  >
                    <span>{tag.name}</span>
                    <span className="text-lg">{on ? "✓" : "+"}</span>
                  </button>
                </li>
              );
            })}
          </ul>
        )}
      </Sheet>
    </div>
  );
}
