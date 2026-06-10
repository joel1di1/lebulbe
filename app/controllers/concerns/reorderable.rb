# Shared ↑/↓ reordering for position-ordered associations (social links,
# donation widgets, playlist items — cf. M3 decision: no drag-and-drop).
module Reorderable
  private

  def move_position(record, direction, scope:)
    siblings = scope.order(:position, :id).to_a
    siblings.each_with_index { |sibling, index| sibling.position = index }

    index = siblings.index(record)
    neighbor_index = index + direction
    return unless neighbor_index.between?(0, siblings.size - 1)

    siblings[index].position, siblings[neighbor_index].position =
      siblings[neighbor_index].position, siblings[index].position

    siblings.each(&:save!)
  end
end
