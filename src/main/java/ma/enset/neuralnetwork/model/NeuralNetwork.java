package ma.enset.neuralnetwork.model;
import ma.enset.neuralnetwork.observer.NetworkObserver;
import ma.enset.neuralnetwork.state.*;
import java.util.*;
public class NeuralNetwork {
 private final List<Layer> layers=new ArrayList<>();
 private final List<NetworkObserver> observers=new ArrayList<>();
 private NetworkState state=new ConstructionState();
 public void addLayer(Layer l){if(!(state instanceof ConstructionState))throw new IllegalStateException("Cannot modify trained network");layers.add(Objects.requireNonNull(l));}
 public void addObserver(NetworkObserver o){observers.add(Objects.requireNonNull(o));}
 public void setState(NetworkState s){state=Objects.requireNonNull(s);for(NetworkObserver o:List.copyOf(observers))o.onStateChanged(s);}
 public NetworkState getState(){return state;}
 public void train(){state.train(this);} public void fit(){state.fit(this);}
 public double[] predict(double[] x){return state.predict(this,x);}
 /** Lifecycle demonstration only: no backpropagation/weight learning is implemented. */
 public void completeTraining(){setState(new TrainedState());}
 public void validateArchitecture(){
  if(layers.size()<2)throw new IllegalStateException("At least two layers required");
  for(int i=1;i<layers.size();i++)if(layers.get(i) instanceof DenseLayer d)
   for(Neuron n:d.getNeurons())if(n.getIncomingConnections().size()!=layers.get(i-1).size())
    throw new IllegalStateException("Every dense neuron needs one incoming connection per previous-layer neuron");
 }
 public double[] forward(double[] x){validateArchitecture();double[] y=layers.get(0).forward(x);for(int i=1;i<layers.size();i++)y=layers.get(i).forward(y);return y;}
}
