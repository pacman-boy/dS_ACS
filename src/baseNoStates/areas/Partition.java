package baseNoStates.areas;

import baseNoStates.visitor.Visitor;
import java.util.ArrayList;
import org.json.JSONArray;
import org.json.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

public class Partition extends Area { // Conjunto de Spaces: Basement, ground floor...
  private static final Logger logger = LoggerFactory.getLogger(Partition.class);
  // Array tipo Area, ya que puede ser tanto Partitions como Spaces
  private final ArrayList<Area> area;

  public Partition(String id) {
    super(id);
    this.area = new ArrayList<>();
  }

  @Override
  public String getId() {
    return this.id;
  }

  // Patro Visitor: se visita a si misma y luego propaga el visitante a cada hijo
  @Override
  public void acceptVisitor(Visitor visitor) {
    visitor.visitPartition(this); // id de la Partition
    for (Area child : this.area) {
      child.acceptVisitor(visitor); // id de cada hijo Space
    }
  }

  public void addArea(Area area) { // Se llama desde DirectoryAreas
    this.area.add(area);
  } // en vez de modificar el constructor, se usa en DirectoryAreas.1

  @Override
  public JSONObject toJson(int depth) {
    // for depth=1 only the root and children,
    // for recursive = all levels use Integer.MAX_VALUE
    JSONObject json = new JSONObject();
    json.put("class", "partition");
    json.put("id", id);
    JSONArray jsonAreas = new JSONArray();
    if (depth > 0) {
      for (Area a : this.area) { // Necessari per evitar tenir stairs i exterior al flutter,
        // ja que no stairs i exterior no tenen portes toSpace
        if (a instanceof Space s && s.getDoorsGivingAccess().isEmpty()) {
          continue;
        }
        jsonAreas.put(a.toJson(depth - 1));
      }
      json.put("areas", jsonAreas);
    }
    return json;
  }
}
