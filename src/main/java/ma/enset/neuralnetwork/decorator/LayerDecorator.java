package ma.enset.neuralnetwork.decorator;
import ma.enset.neuralnetwork.model.Layer;
public abstract class LayerDecorator implements Layer {
 protected final Layer decorated;
 protected LayerDecorator(Layer l){decorated=java.util.Objects.requireNonNull(l);}
 public int size(){return decorated.size();}
}
