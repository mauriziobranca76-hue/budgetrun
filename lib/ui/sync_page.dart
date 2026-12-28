import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../main.dart';
import 'app_icons.dart';

class SyncPage extends StatelessWidget {
  const SyncPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sincronizzazione')),
      body: ListenableBuilder(
        listenable: sync,
        builder: (context, _) {
          final scheme = Theme.of(context).colorScheme;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: Icon(
                    sync.signedIn
                        ? ic(Icons.cloud_done_outlined)
                        : ic(Icons.cloud_off_outlined),
                  ),
                  title: Text(
                    sync.signedIn
                        ? (sync.auth.email ?? 'Account Google')
                        : 'Non collegato',
                  ),
                  subtitle: Text(
                    sync.signedIn ? 'I dati si allineano con Google Drive' : 'Accedi con Google per avere gli stessi dati su PC e telefono',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (!sync.signedIn)
                FilledButton.icon(
                  onPressed: sync.signIn,
                  icon: Icon(ic(Icons.login)),
                  label: const Text('Accedi con Google'),
                )
              else ...[
                FilledButton.icon(
                  onPressed: sync.syncing ? null : sync.syncNow,
                  icon: sync.syncing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(ic(Icons.sync)),
                  label: Text(
                    sync.syncing
                        ? 'Sincronizzazione in corso…'
                        : 'Sincronizza ora',
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: sync.signOut,
                  icon: Icon(ic(Icons.logout)),
                  label: const Text('Esci'),
                ),
              ],
              const SizedBox(height: 16),
              if (sync.lastSync != null)
                Text(
                  'Ultima sincronizzazione: ${DateFormat('d MMM y, HH:mm', 'it_IT').format(sync.lastSync!)}',
                ),
              if (sync.error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    sync.error!,
                    style: TextStyle(color: scheme.error),
                  ),
                ),
              const SizedBox(height: 24),
              Text(
                'La sincronizzazione parte da sola all\'avvio, pochi secondi dopo ogni modifica e ogni 5 minuti. '
                'I dati stanno in una cartella nascosta dell\'app nel tuo Google Drive: l\'app non vede gli altri tuoi file.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          );
        },
      ),
    );
  }
}
