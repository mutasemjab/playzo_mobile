import 'package:file_selector/file_selector.dart';

import '../../ui/kit.dart';

extension on BuildContext {
  String status(String key) => switch (key) {
    'pending' => l.pending,
    'rejected' => l.rejected,
    'archived' => l.archived,
    'published' => l.published,
    _ => key,
  };
}

class StudioPage extends StatefulWidget {
  const StudioPage({super.key});
  @override
  State<StudioPage> createState() => _StudioPageState();
}

class _StudioPageState extends State<StudioPage> {
  late final list = PagedCubit<Submission>(context.read<Studio>().games)
    ..refresh();
  @override
  void dispose() {
    list.close();
    super.dispose();
  }

  Future<void> open(Widget page) async {
    final done = await context.pushPage<bool>(page);
    if (mounted && done == true) {
      context.notify(context.l.saved);
      list.refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return SurfacePage(
      l.studio,
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ActionButton(
              l.submit,
              () => open(const _SubmissionForm()),
              icon: P.plus,
            ),
            SectionTitle(l.myGames),
            Expanded(
              child: AsyncBody(list, list.refresh, (batch) {
                if (batch.items.isEmpty) {
                  return Zero(l.empty, icon: P.code, hint: l.submitHint);
                }
                return RefreshIndicator(
                  onRefresh: list.refresh,
                  child: ListView(
                    children: [
                      for (final item in batch.items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Panel(
                            padding: 4,
                            child: ListTile(
                              title: Text(item.name),
                              subtitle: Text(context.status(item.status)),
                              trailing: Icon(I.chartBar, color: context.accent),
                              onTap: () => open(_Metrics(item)),
                            ),
                          ),
                        ),
                      if (batch.more)
                        TextButton(onPressed: list.more, child: Text(l.more)),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _Metrics extends StatefulWidget {
  const _Metrics(this.item);
  final Submission item;
  @override
  State<_Metrics> createState() => _MetricsState();
}

class _MetricsState extends State<_Metrics> {
  final summary = LoadCubit<Analytics>();
  final secret = LoadCubit<String>();
  @override
  void initState() {
    super.initState();
    load();
  }

  void load() =>
      summary.run(() => context.read<Studio>().analytics(widget.item.id!));
  @override
  void dispose() {
    summary.close();
    secret.close();
    super.dispose();
  }

  Future<void> reveal() async {
    final value = await secret.run(
      () => context.read<Studio>().key(widget.item.id!),
    );
    if (!mounted) return;
    if (value == null) {
      context.notify(context.explain(secret.state.problem));
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l.keyHint),
        content: SelectableText(value, textDirection: TextDirection.ltr),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(ctx.l.dismiss),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.item, l = context.l;
    return SurfacePage(
      g.name,
      AsyncBody(
        summary,
        load,
        (a) => ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Text(context.status(g.status), style: context.heading(19)),
            if (g.note != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(g.note!),
              ),
            const SizedBox(height: 18),
            Stats([
              (F.users, '${a.players}', l.players),
              (F.gameController, '${a.plays}', l.plays),
              (F.timer, '${a.seconds}${l.second}', l.duration),
            ]),
            SectionTitle(l.earnings),
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${(a.micros / 1e6).toStringAsFixed(4)} USD',
                    style: context.heading(28),
                    textDirection: TextDirection.ltr,
                  ),
                  const SizedBox(height: 10),
                  Text('${l.qualified}  ${a.days} × ${a.rate / 1e6} USD'),
                  const SizedBox(height: 10),
                  Text(
                    l.earnHint,
                    style: TextStyle(color: context.muted, height: 1.7),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (['pending', 'rejected'].contains(g.status))
              ActionButton(l.editSubmission, () async {
                final changed = await context.pushPage<bool>(
                  _SubmissionForm(item: g),
                );
                if (changed == true && context.mounted) {
                  Navigator.pop(context, true);
                }
              }),
            if (g.signed)
              TextButton.icon(
                onPressed: reveal,
                icon: const Icon(I.key),
                label: Text(l.key),
              ),
          ],
        ),
      ),
    );
  }
}

class _SubmissionForm extends StatefulWidget {
  const _SubmissionForm({this.item});
  final Submission? item;
  @override
  State<_SubmissionForm> createState() => _SubmissionFormState();
}

class _SubmissionFormState extends State<_SubmissionForm> {
  final form = GlobalKey<FormState>();
  final request = LoadCubit<bool>();
  late final name = TextEditingController(text: widget.item?.name),
      description = TextEditingController(text: widget.item?.description),
      url = TextEditingController(text: widget.item?.url),
      preview = TextEditingController(text: widget.item?.preview),
      target = TextEditingController(
        text: widget.item?.target.toString() ?? '100',
      ),
      max = TextEditingController(
        text: widget.item?.max.toString() ?? '1000000',
      );
  late bool signed = widget.item?.signed ?? false;
  late int? categoryId = widget.item?.categoryId;
  ImageUpload? image;
  @override
  void dispose() {
    for (final f in [name, url, preview, description, target, max]) {
      f.dispose();
    }
    request.close();
    super.dispose();
  }

  Future<void> pick() async {
    try {
      final x = await openFile(
        acceptedTypeGroups: const [
          XTypeGroup(
            label: 'Images',
            extensions: ['jpg', 'jpeg', 'png', 'webp'],
            uniformTypeIdentifiers: [
              'public.jpeg',
              'public.png',
              'org.webmproject.webp',
            ],
            mimeTypes: ['image/jpeg', 'image/png', 'image/webp'],
          ),
        ],
      );
      if (x == null) return;
      if (await x.length() > 4 * 1024 * 1024) throw Problem.invalid;
      final bytes = await x.readAsBytes();
      if (mounted) setState(() => image = (bytes: bytes, name: x.name));
    } catch (_) {
      if (mounted) context.notify(context.l.imageHint);
    }
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    final game = Submission(
      id: widget.item?.id,
      name: name.text.trim(),
      description: description.text.trim(),
      url: url.text.trim(),
      preview: preview.text.trim(),
      categoryId: categoryId!,
      max: int.parse(max.text),
      target: int.parse(target.text),
      signed: signed,
      image: image,
    );
    final done = await request.run(() async {
      await context.read<Studio>().submit(game);
      return true;
    });
    if (!mounted) return;
    if (done == true) {
      Navigator.pop(context, true);
    } else {
      context.notify(context.explain(request.state.problem));
    }
  }

  String? validateLink(String? text) {
    final link = Uri.tryParse(text!.trim());
    return link?.scheme == 'https' &&
            link!.host.isNotEmpty &&
            link.userInfo.isEmpty
        ? null
        : context.l.invalid;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, categories = context.read<LoadCubit<List<Category>>>();
    return SurfacePage(
      widget.item == null ? l.submit : l.editSubmission,
      AsyncBody(
        categories,
        () => categories.run(context.read<Catalog>().categories),
        (items) => Form(
          key: form,
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Text(l.submitHint, style: TextStyle(color: context.muted)),
              const SizedBox(height: 16),
              TextFormField(
                controller: name,
                decoration: InputDecoration(labelText: l.gameName),
                maxLength: 120,
                validator: (v) => v!.trim().isEmpty ? l.requiredField : null,
              ),
              TextFormField(
                controller: description,
                decoration: InputDecoration(labelText: l.description),
                minLines: 2,
                maxLines: 5,
                maxLength: 2000,
                validator: (v) => v!.trim().isEmpty ? l.requiredField : null,
              ),
              DropdownButtonFormField<int>(
                initialValue: categoryId,
                decoration: InputDecoration(labelText: l.category),
                validator: (v) => v == null ? l.requiredField : null,
                items: [
                  for (final c in items)
                    DropdownMenuItem(
                      value: c.id,
                      child: Text(c.label(context.lang)),
                    ),
                ],
                onChanged: (v) => categoryId = v,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: url,
                keyboardType: TextInputType.url,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(labelText: l.gameUrl),
                validator: validateLink,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: preview,
                keyboardType: TextInputType.url,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(labelText: l.previewUrl),
                validator: (v) => v!.trim().isEmpty ? null : validateLink(v),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.image),
                subtitle: Text(image?.name ?? l.imageHint),
                onTap: pick,
                trailing: const Icon(I.imageSquare),
              ),
              Row(
                spacing: 10,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final c in [target, max])
                    Expanded(
                      child: TextFormField(
                        controller: c,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: c == max ? l.maxScore : l.target,
                          errorMaxLines: 3,
                        ),
                        validator: (v) {
                          final n = int.tryParse(v!) ?? 0;
                          return n <
                                      (c == target
                                          ? 1
                                          : int.tryParse(target.text) ?? 1) ||
                                  n > 1000000000
                              ? l.invalid
                              : null;
                        },
                      ),
                    ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.signedMode),
                subtitle: Text(l.signedHint),
                value: signed,
                onChanged: (v) => setState(() => signed = v),
              ),
              const SizedBox(height: 12),
              BlocBuilder<LoadCubit<bool>, AsyncState<bool>>(
                bloc: request,
                builder: (ctx, state) =>
                    ActionButton(l.review, submit, busy: state.busy),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
