import 'package:flutter/material.dart';
import '../core/theme/kinekt_theme.dart';
import '../models/session_telemetry.dart';

class AuditCard extends StatelessWidget {
  final CreditAudit audit;

  const AuditCard({
    super.key,
    required this.audit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18.0),
      decoration: BoxDecoration(
        color: KinektTheme.darkSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KinektTheme.emeraldAligned.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: KinektTheme.emeraldAligned.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.verified_user_outlined, color: KinektTheme.emeraldAligned, size: 18),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Privacy & Cloud Stewardship',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.white12),
                ),
                child: const Text(
                  'DPDP 2026',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: KinektTheme.emeraldAligned),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // 4-Quadrant Metric Bento
          Row(
            children: [
              // Video Uploaded (Guaranteed 0 B)
              Expanded(
                child: _buildMetricItem(
                  label: 'Video Uploaded',
                  value: '${audit.videoBytesUploaded} Bytes',
                  valueColor: KinektTheme.emeraldAligned,
                  subtext: '0 B on disk/cloud',
                ),
              ),
              Container(width: 1, height: 42, color: KinektTheme.darkBorder),
              // JSON Telemetry Size
              Expanded(
                child: _buildMetricItem(
                  label: 'Kinematic JSON',
                  value: '${(audit.payloadBytes / 1024).toStringAsFixed(1)} KB',
                  valueColor: Colors.cyanAccent,
                  subtext: '${audit.payloadBytes} bytes sent',
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),
          const Divider(color: KinektTheme.darkBorder, height: 1),
          const SizedBox(height: 10),

          Row(
            children: [
              // Tokens Consumed
              Expanded(
                child: _buildMetricItem(
                  label: 'Gemini Tokens',
                  value: '~${audit.inputTokens + audit.outputTokens}',
                  valueColor: Colors.white,
                  subtext: '${audit.inputTokens} in / ${audit.outputTokens} out',
                ),
              ),
              Container(width: 1, height: 42, color: KinektTheme.darkBorder),
              // Estimated Cloud Cost in INR
              Expanded(
                child: _buildMetricItem(
                  label: 'Est. Cloud Cost',
                  value: '₹${audit.estimatedCostInr.toStringAsFixed(2)}',
                  valueColor: Colors.purpleAccent,
                  subtext: 'Scale-to-Zero Run',
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black38,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              children: [
                Icon(Icons.shield_outlined, size: 13, color: Colors.white60),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Raw camera frames processed in RAM only and purged upon landmark extraction.',
                    style: TextStyle(fontSize: 10.5, color: Colors.white60),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem({
    required String label,
    required String value,
    required Color valueColor,
    required String subtext,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: Colors.white60, letterSpacing: 0.5),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: valueColor, fontFamily: 'monospace'),
          ),
          Text(
            subtext,
            style: const TextStyle(fontSize: 9.5, color: Colors.white38),
          ),
        ],
      ),
    );
  }
}
